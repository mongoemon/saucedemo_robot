*** Settings ***
Documentation    Product page tests: add/remove items, sorting, and product detail navigation.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Resource         ${CURDIR}/../../resource/web/product_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        product

*** Test Cases ***
TC_Product_001 - Add a product to cart
    [Documentation]    Verify a single add-to-cart updates the badge count and flips the button to Remove.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Add Products To Cart    ${red_tshirt_add_to_cart_button}
    Verify Cart Badge Count Is    1
    Verify Red T-Shirt Button Changed To Remove

TC_Product_002 - Add multiple products to cart
    [Documentation]    Verify adding five products updates the badge count and flips all buttons to Remove.
    [Tags]    smoke    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}    ${onesie_add_to_cart_button}
    Verify Cart Badge Count Is    5
    Verify Sauce Labs Product Buttons Changed To Remove

TC_Product_003 - Remove products from cart until 0
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}    ${bolt_tshirt_add_to_cart_button}    ${fleece_jacket_add_to_cart_button}    ${onesie_add_to_cart_button}
    Verify Cart Badge Count Is    5
    Verify Sauce Labs Product Buttons Changed To Remove
    Remove Sauce Labs Products From Cart
    Verify Cart Badge Count Is 0

TC_Product_004 - Sorting by Name (A to Z)
    [Tags]    positive    sorting
    Login With Valid Credentials
    Verify Product Name Sorting    ${sort_atoz}    ${False}

TC_Product_005 - Sorting by Name (Z to A)
    [Tags]    positive    sorting
    Login With Valid Credentials
    Verify Product Name Sorting    ${sort_ztoa}    ${True}

TC_Product_006 - Sorting by Price (Low to High)
    [Tags]    positive    sorting
    Login With Valid Credentials
    Verify Product Price Sorting    ${sort_lowtohigh}    ${False}

TC_Product_007 - Sorting by Price (High to Low)
    [Tags]    positive    sorting
    Login With Valid Credentials
    Verify Product Price Sorting    ${sort_hightolow}    ${True}

TC_Product_008 - Add product to cart from product detail by clicking on product name at product list
    [Tags]    positive
    Login With Valid Credentials
    Click On Product Name At Product List    ${red_tshirt_name_label}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Add Product To Cart From Product Detail Page
    Verify Cart Badge Count Is    1

TC_Product_009 - Add product to cart from product detail by clicking on product image at product list
    [Tags]    positive
    Login With Valid Credentials
    Click On Product Image At Product List    ${onesie_image}
    Verify Product Detail Page Is Opened    ${onesie_name}
    Add Product To Cart From Product Detail Page
    Verify Cart Badge Count Is    1

TC_Product_010 - Add product to cart from product detail by clicking on product name at cart page
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${red_tshirt_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Product Name from Cart Page    ${red_tshirt_name_label_cart}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Click Remove Button On Product Detail Page
    Verify Button Becomes Add To Cart On Product Detail Page
    Add Product To Cart From Product Detail Page
    Verify Cart Badge Count Is    1

TC_Product_011 - Remove product from cart by clicking from product detail page
    [Tags]    positive
    Login With Valid Credentials
    Click On Product Name At Product List    ${red_tshirt_name_label}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Add Product To Cart From Product Detail Page
    Verify Cart Badge Count Is    1
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Click Remove Button On Product Detail Page
    Verify Button Becomes Add To Cart On Product Detail Page

TC_Product_012 - Remove product from cart by clicking from cart page
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${red_tshirt_add_to_cart_button}
    Click On Shopping Cart Icon
    Click Product Name from Cart Page    ${red_tshirt_name_label_cart}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Click Remove Button On Product Detail Page
    Verify Button Becomes Add To Cart On Product Detail Page

TC_Product_013 - Verify clicking on back button from product detail page goes back to product page
    [Tags]    positive
    Login With Valid Credentials
    Click On Product Name At Product List    ${red_tshirt_name_label}
    Verify Product Detail Page Is Opened    ${red_tshirt_name}
    Go Back To Product Page
