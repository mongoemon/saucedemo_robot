*** Settings ***
Library    RequestsLibrary
Library    Collections

*** Variables ***
${base_url}                  https://www.saucedemo.com
${home_path}                 /
${inventory_path}            /inventory.html
${cart_path}                 /cart.html
${checkout_step_one_path}    /checkout-step-one.html
${checkout_step_two_path}    /checkout-step-two.html
${checkout_complete_path}    /checkout-complete.html
${session_alias}             saucedemo
${expected_title_html}       Swag Labs
${content_type_html}         text/html
${max_response_ms}           3000

*** Keywords ***
Create HTTP Session
    [Documentation]    Initialise a reusable requests session pointed at the SauceDemo base URL.
    Create Session    ${session_alias}    ${base_url}    verify=True

Get Response
    [Documentation]    Send an HTTP GET to the given path and return the response object.
    [Arguments]    ${path}=${home_path}
    ${response}=    GET On Session    ${session_alias}    ${path}
    RETURN    ${response}

Verify Status Is OK
    [Documentation]    Assert the HTTP response status code is 200.
    [Arguments]    ${response}
    Should Be Equal As Integers    ${response.status_code}    200

Verify Content Type Is HTML
    [Documentation]    Assert the Content-Type header includes text/html.
    [Arguments]    ${response}
    Should Contain    ${response.headers['Content-Type']}    ${content_type_html}

Verify Response Contains
    [Documentation]    Assert the response body contains the expected substring.
    [Arguments]    ${response}    ${expected}
    Should Contain    ${response.text}    ${expected}

Verify Response Time Within
    [Documentation]    Assert the response round-trip time is under the given millisecond threshold.
    [Arguments]    ${response}    ${max_ms}=${max_response_ms}
    ${elapsed_ms}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
    Should Be True    ${elapsed_ms} < ${max_ms}
    ...    Response took ${elapsed_ms:.0f}ms, threshold is ${max_ms}ms

Verify Header Present
    [Documentation]    Assert the named response header exists.
    [Arguments]    ${response}    ${header_name}
    Dictionary Should Contain Key    ${response.headers}    ${header_name}

Verify Header Value
    [Documentation]    Assert a specific response header has the expected value.
    [Arguments]    ${response}    ${header_name}    ${expected_value}
    ${actual}=    Get From Dictionary    ${response.headers}    ${header_name}
    Should Be Equal    ${actual}    ${expected_value}
