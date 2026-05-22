*** Settings ***
Documentation    Browser localStorage API tests for SauceDemo.
...              Validates that cart state, session state, and data persistence
...              are correctly managed through the browser's localStorage API.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Resource         ${CURDIR}/../../resource/web/product_page.resource
Resource         ${CURDIR}/../../resource/api/storage_api.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        api    storage

*** Test Cases ***
# ── Session State Tests ───────────────────────────────────────────────────────

TC_Storage_001 - Session username is stored in localStorage after successful login
    [Documentation]    Verify the app writes the username to localStorage on successful login.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Verify Session Username In LocalStorage    ${standard_user}

TC_Storage_002 - Session username is cleared in localStorage after logout
    [Documentation]    Verify the app removes the session key from localStorage when the user logs out.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Click Logout Button
    Verify Session Is Cleared In LocalStorage

TC_Storage_003 - Failed login does not create a session in localStorage
    [Documentation]    Verify a locked-out user cannot establish a session entry in localStorage.
    [Tags]    negative
    Login With Credentials    ${locked_out_user}    ${valid_password}
    Verify Session Is Cleared In LocalStorage

# ── Cart State Tests ──────────────────────────────────────────────────────────

TC_Storage_004 - Cart item is stored in localStorage after adding one product
    [Documentation]    Verify adding one product writes one item ID to the localStorage cart.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    1

TC_Storage_005 - Multiple cart items are stored correctly in localStorage
    [Documentation]    Verify adding three products writes three item IDs to the localStorage cart.
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart
    ...    ${backpack_add_to_cart_button}
    ...    ${bike_light_add_to_cart_button}
    ...    ${bolt_tshirt_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    3

TC_Storage_006 - Cart count decrements in localStorage when a product is removed
    [Documentation]    Verify removing one of two products reduces the localStorage cart from 2 to 1.
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    2
    Click Button    id:${backpack_remove_button}
    Wait Until Element Is Visible    id:${backpack_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    1

TC_Storage_007 - Cart is empty in localStorage after removing all products
    [Documentation]    Verify removing the last product leaves an empty array in localStorage.
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    1
    Click Button    id:${backpack_remove_button}
    Wait Until Element Is Visible    id:${backpack_add_to_cart_button}
    Verify Cart Is Empty In LocalStorage

# ── Persistence Tests ─────────────────────────────────────────────────────────

TC_Storage_008 - Cart localStorage persists across a page reload
    [Documentation]    Verify cart items remain in localStorage after the page is refreshed.
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    2
    Reload Page
    Verify Cart Item Count In LocalStorage    2

TC_Storage_009 - Cart badge reflects state directly injected into localStorage
    [Documentation]    Verify the UI cart badge re-renders from localStorage state on page load.
    ...                Product IDs 4 (Backpack) and 0 (Bike Light) are written directly.
    [Tags]    positive
    Login With Valid Credentials
    Inject Cart Items Via LocalStorage    [4, 0]
    Verify Cart Badge Count Is    2
