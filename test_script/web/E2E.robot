*** Settings ***
Documentation    End-to-end order flow tests covering login → add to cart → checkout → complete → logout.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Resource         ${CURDIR}/../../resource/web/product_page.resource
Resource         ${CURDIR}/../../resource/web/cart_page.resource
Resource         ${CURDIR}/../../resource/web/checkout_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        e2e    smoke

*** Test Cases ***
TC_E2E_001 - Verify full order flow with subset of products
    [Documentation]    Login, add four products, verify cart, checkout, complete order, and logout.
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}
    Click On Shopping Cart Icon
    ${names}    ${descs}    ${prices}    ${count}    Get Cart Item Details
    Verify Cart Badge Count Is    ${count}
    Click Checkout Button
    Submit User Information    ${first_name}    ${last_name}    ${postal_code}
    Verify Checkout Overview Page Is Opened
    Click Finish Button
    Verify Checkout Complete Page Displays Correct Information
    Click Logout Button

TC_E2E_002 - Verify full order flow with all products
    [Documentation]    Login, add all six products, verify cart, checkout, complete order, and logout.
    Login With Valid Credentials
    Add Products To Cart    @{ALL_PRODUCTS}
    Click On Shopping Cart Icon
    ${names}    ${descs}    ${prices}    ${count}    Get Cart Item Details
    Verify Cart Badge Count Is    ${count}
    Click Checkout Button
    Submit User Information    ${first_name}    ${last_name}    ${postal_code}
    Verify Checkout Overview Page Is Opened
    Click Finish Button
    Verify Checkout Complete Page Displays Correct Information
    Click Logout Button
