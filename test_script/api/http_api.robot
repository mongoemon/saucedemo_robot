*** Settings ***
Documentation    HTTP-level API tests for SauceDemo.
...              Validates status codes, content types, response body content,
...              performance thresholds, and security headers — all without a browser.
Resource         ${CURDIR}/../../resource/api/http_api.resource
Suite Setup      Create HTTP Session
Test Tags        api    http

*** Test Cases ***
# ── Status Code Tests ─────────────────────────────────────────────────────────

TC_HTTP_001 - Home page returns HTTP 200
    [Documentation]    Verify the login/home page is reachable.
    [Tags]    smoke    positive
    ${response}=    Get Response    ${home_path}
    Verify Status Is OK    ${response}

TC_HTTP_002 - Inventory page returns HTTP 200
    [Documentation]    Verify the inventory/product listing page is reachable.
    [Tags]    smoke    positive
    ${response}=    Get Response    ${inventory_path}
    Verify Status Is OK    ${response}

TC_HTTP_003 - Cart page returns HTTP 200
    [Documentation]    Verify the shopping cart page is reachable.
    [Tags]    positive
    ${response}=    Get Response    ${cart_path}
    Verify Status Is OK    ${response}

TC_HTTP_004 - Checkout step one page returns HTTP 200
    [Documentation]    Verify the checkout information form page is reachable.
    [Tags]    positive
    ${response}=    Get Response    ${checkout_step_one_path}
    Verify Status Is OK    ${response}

TC_HTTP_005 - Checkout step two page returns HTTP 200
    [Documentation]    Verify the checkout overview page is reachable.
    [Tags]    positive
    ${response}=    Get Response    ${checkout_step_two_path}
    Verify Status Is OK    ${response}

TC_HTTP_006 - Checkout complete page returns HTTP 200
    [Documentation]    Verify the order confirmation page is reachable.
    [Tags]    positive
    ${response}=    Get Response    ${checkout_complete_path}
    Verify Status Is OK    ${response}

# ── Content Type Tests ────────────────────────────────────────────────────────

TC_HTTP_007 - Home page Content-Type is text/html
    [Documentation]    Verify the server declares HTML as the content type.
    [Tags]    smoke    positive
    ${response}=    Get Response    ${home_path}
    Verify Content Type Is HTML    ${response}

TC_HTTP_008 - Inventory page Content-Type is text/html
    [Documentation]    Verify the inventory page content type is HTML.
    [Tags]    positive
    ${response}=    Get Response    ${inventory_path}
    Verify Content Type Is HTML    ${response}

# ── Response Body Tests ───────────────────────────────────────────────────────

TC_HTTP_009 - Home page body contains site title
    [Documentation]    Verify the HTML response includes the Swag Labs branding.
    [Tags]    positive
    ${response}=    Get Response    ${home_path}
    Verify Response Contains    ${response}    ${expected_title_html}

TC_HTTP_010 - Inventory page body contains site title
    [Documentation]    Verify the inventory page HTML includes the Swag Labs branding.
    [Tags]    positive
    ${response}=    Get Response    ${inventory_path}
    Verify Response Contains    ${response}    ${expected_title_html}

# ── Performance Tests ─────────────────────────────────────────────────────────

TC_HTTP_011 - Home page responds within 3 seconds
    [Documentation]    Verify the home page round-trip time is under 3 000 ms.
    [Tags]    performance    positive
    ${response}=    Get Response    ${home_path}
    Verify Response Time Within    ${response}

TC_HTTP_012 - All application pages respond within 3 seconds
    [Documentation]    Verify every route responds within the 3 000 ms threshold.
    [Tags]    performance    positive
    [Template]    Page Responds Within Threshold
    ${home_path}
    ${inventory_path}
    ${cart_path}
    ${checkout_step_one_path}
    ${checkout_step_two_path}
    ${checkout_complete_path}

# ── Security Header Tests ─────────────────────────────────────────────────────

TC_HTTP_013 - Response includes X-Content-Type-Options header
    [Documentation]    Verify the server sets the nosniff directive to prevent MIME-type sniffing.
    [Tags]    security    positive
    ${response}=    Get Response    ${home_path}
    Verify Header Present    ${response}    X-Content-Type-Options

TC_HTTP_014 - Response includes X-Frame-Options header
    [Documentation]    Verify the server sets a clickjacking protection header.
    [Tags]    security    positive
    ${response}=    Get Response    ${home_path}
    Verify Header Present    ${response}    X-Frame-Options

TC_HTTP_015 - Response includes Strict-Transport-Security header
    [Documentation]    Verify the server enforces HTTPS via HSTS.
    [Tags]    security    positive
    ${response}=    Get Response    ${home_path}
    Verify Header Present    ${response}    Strict-Transport-Security

*** Keywords ***
Page Responds Within Threshold
    [Documentation]    Assert a single path responds within the default time threshold.
    [Arguments]    ${path}
    ${response}=    Get Response    ${path}
    Verify Response Time Within    ${response}
