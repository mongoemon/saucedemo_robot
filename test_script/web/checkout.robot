*** Settings ***
Documentation    Checkout flow tests: info form validation, overview display, order completion, and cancellation.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Resource         ${CURDIR}/../../resource/web/product_page.resource
Resource         ${CURDIR}/../../resource/web/cart_page.resource
Resource         ${CURDIR}/../../resource/web/checkout_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        checkout

*** Test Cases ***
TC_Checkout_Info_001 - Verify checkout your information with valid data
    [Tags]    smoke    positive
    [Template]    Checkout Info Template
    ${first_name}    ${last_name}    ${postal_code}    ${success}

TC_Checkout_Info_002 - Verify checkout your information with empty all fields
    [Tags]    negative
    [Template]    Checkout Info Template
    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${error_firstname_message}

TC_Checkout_Info_003 - Verify checkout your information with empty first name
    [Tags]    negative
    [Template]    Checkout Info Template
    ${EMPTY}    ${last_name}    ${postal_code}    ${error_firstname_message}

TC_Checkout_Info_004 - Verify checkout your information with empty last name
    [Tags]    negative
    [Template]    Checkout Info Template
    ${first_name}    ${EMPTY}    ${postal_code}    ${error_lastname_message}

TC_Checkout_Info_005 - Verify checkout your information with empty postal code
    [Tags]    negative
    [Template]    Checkout Info Template
    ${first_name}    ${last_name}    ${EMPTY}    ${error_postalcode_message}

TC_Checkout_Info_006 - Verify cancel button works correctly
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Checkout Button
    Click Cancel Button

TC_Checkout_Overview_001 - Verify checkout overview displays correct information
    [Tags]    smoke    positive
    Navigate To Checkout Overview    ${red_tshirt_add_to_cart_button}
    Verify Checkout Display Correct Information

TC_Checkout_Overview_002 - Verify clicking on product name in checkout overview page
    [Tags]    positive
    Navigate To Checkout Overview    ${red_tshirt_add_to_cart_button}
    Click Product Name from Cart Page    ${red_tshirt_name_label_cart}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}

TC_Checkout_Overview_003 - Verify multiple items in checkout overview page
    [Tags]    positive
    Navigate To Checkout Overview    @{ALL_PRODUCTS}
    Verify Checkout Display Correct Information

TC_Checkout_Overview_004 - Verify finished checkout order
    [Tags]    smoke    positive
    Navigate To Checkout Overview    @{ALL_PRODUCTS}
    Click Finish Button
    Verify Checkout Complete Page Displays Correct Information

TC_Checkout_Overview_005 - Verify cancelled order
    [Tags]    positive
    Navigate To Checkout Overview    @{ALL_PRODUCTS}
    Click Cancel Button From Checkout Overview Page


*** Keywords ***
Checkout Info Template
    [Documentation]    Log in, add one product, proceed to checkout info, submit the form, and verify the expected outcome.
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}    ${expected}
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Checkout Button
    Submit User Information    ${first_name}    ${last_name}    ${postal_code}
    IF    '${expected}' == 'success'
        Verify Checkout Overview Page Is Opened
    ELSE
        Wait Until Element Contains    ${error_locator}    ${expected}
    END

Navigate To Checkout Overview
    [Documentation]    Log in, add the given products, go through cart and info, and land on the overview page.
    [Arguments]    @{products}
    Login With Valid Credentials
    Add Products To Cart    @{products}
    Click On Shopping Cart Icon
    Click Checkout Button
    Submit User Information    ${first_name}    ${last_name}    ${postal_code}
    Verify Checkout Overview Page Is Opened
