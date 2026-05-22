*** Settings ***
Library    SeleniumLibrary
Library    Collections

*** Variables ***
${browser}                  Chrome
${base_url}                 https://www.saucedemo.com/
${inventory_url}            https://www.saucedemo.com/inventory.html
${cart_url}                 https://www.saucedemo.com/cart.html
${checkout_info_url}        https://www.saucedemo.com/checkout-step-one.html
${checkout_overview_url}    https://www.saucedemo.com/checkout-step-two.html
${checkout_complete_url}    https://www.saucedemo.com/checkout-complete.html
${site_title}               Swag Labs
${shopping_cart_link}       css:[data-test="shopping-cart-link"]
${shopping_cart_badge}      css:[data-test="shopping-cart-badge"]

*** Keywords ***
Open Login Page
    [Documentation]    Launch Chrome incognito with password-manager pop-ups disabled.
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    ${prefs}=    Create Dictionary
    ...    credentials_enable_service=${False}
    ...    profile.password_manager_enabled=${False}
    ...    profile.password_manager_leak_detection=${False}
    ...    autofill.profile_enabled=${False}
    ...    autofill.credit_card_enabled=${False}
    Call Method    ${chrome_options}    add_experimental_option    prefs    ${prefs}
    ${arg1}=    Set Variable    --disable-features=PasswordLeakDetection
    ${arg2}=    Set Variable    --disable-save-password-bubble
    ${arg3}=    Set Variable    --incognito
    Call Method    ${chrome_options}    add_argument    ${arg1}
    Call Method    ${chrome_options}    add_argument    ${arg2}
    Call Method    ${chrome_options}    add_argument    ${arg3}
    Open Browser    ${base_url}    ${browser}    options=${chrome_options}
    Maximize Browser Window

Get Texts From Elements
    [Documentation]    Return a list of visible text values from all elements matching the locator.
    [Arguments]    ${locator}
    ${elements}=    Get WebElements    ${locator}
    ${texts}=    Create List
    FOR    ${el}    IN    @{elements}
        ${text}=    Get Text    ${el}
        Append To List    ${texts}    ${text}
    END
    RETURN    ${texts}
