*** Settings ***
Documentation    Cart page tests: item display, remove, continue shopping, and checkout navigation.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Resource         ${CURDIR}/../../resource/web/product_page.resource
Resource         ${CURDIR}/../../resource/web/cart_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        cart

*** Test Cases ***
TC_Cart_001 - Verify product display correctly
    [Documentation]    Add four products and verify names, descriptions, prices, and badge count in cart.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}
    Click On Shopping Cart Icon
    ${names}    ${descs}    ${prices}    ${count}    Get Cart Item Details
    Verify 4 Items In Cart    ${names}    ${descs}    ${prices}
    Verify Cart Badge Count Is    ${count}

TC_Cart_002 - Verify single product display correctly
    [Documentation]    Add one product via the detail page and verify name, description, price, and badge count in cart.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Click On Product Name At Product List    ${backpack_name_label}
    Verify Product Detail Page Is Opened    ${backpack_name}
    Add Product To Cart From Product Detail Page
    Click On Shopping Cart Icon
    ${names}    ${descs}    ${prices}    ${count}    Get Cart Item Details
    Verify Single Item In Cart    ${names}    ${descs}    ${prices}
    Verify Cart Badge Count Is    ${count}

TC_Cart_003 - Verify remove a product from cart
    [Documentation]    Remove one item from a four-item cart and verify the badge count decreases.
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Remove Button On Cart Page    ${backpack_remove_button}
    ${names}    ${descs}    ${prices}    ${count}    Get Cart Item Details
    Verify Cart Badge Count Is    ${count}

TC_Cart_004 - Verify empty cart after remove all products
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Remove Button On Cart Page    ${backpack_remove_button}    ${bike_light_remove_button}    ${bolt_tshirt_remove_button}    ${fleece_jacket_remove_button}
    Verify Cart Badge Count Is 0

TC_Cart_005 - Verify continue shopping button navigation
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Continue Shopping Button
    Verify Product Page Is Opened

TC_Cart_006 - Verify checkout button navigation
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Checkout Button
