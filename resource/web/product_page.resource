*** Settings ***
Library    String
Resource    ${CURDIR}/common.resource

*** Variables ***
# Product names
${backpack_name}            Sauce Labs Backpack
${bike_light_name}          Sauce Labs Bike Light
${bolt_tshirt_name}         Sauce Labs Bolt T-Shirt
${fleece_jacket_name}       Sauce Labs Fleece Jacket
${onesie_name}              Sauce Labs Onesie
${red_tshirt_name}          Test.allTheThings() T-Shirt (Red)

# Product list locators
${sort_dropdown}            css:.product_sort_container
${product_name_items}       css:[data-test="inventory-item-name"]
${product_desc_items}       css:[data-test="inventory-item-desc"]
${product_price_items}      css:[data-test="inventory-item-price"]
${product_detail_url}       /inventory-item.html?id=

# Sort option values
${sort_atoz}                az
${sort_ztoa}                za
${sort_lowtohigh}           lohi
${sort_hightolow}           hilo

# Product name link locators (for clicking to detail page)
${backpack_name_label}          link:Sauce Labs Backpack
${bike_light_name_label}        link:Sauce Labs Bike Light
${bolt_tshirt_name_label}       link:Sauce Labs Bolt T-Shirt
${fleece_jacket_name_label}     link:Sauce Labs Fleece Jacket
${onesie_name_label}            link:Sauce Labs Onesie
${red_tshirt_name_label}        link:Test.allTheThings() T-Shirt (Red)
${red_tshirt_name_label_cart}   css:div.inventory_item_name[data-test="inventory-item-name"]
${onesie_image}                 css:[data-test="inventory-item-sauce-labs-onesie-img"]

# Add-to-cart button IDs
${backpack_add_to_cart_button}          add-to-cart-sauce-labs-backpack
${bike_light_add_to_cart_button}        add-to-cart-sauce-labs-bike-light
${bolt_tshirt_add_to_cart_button}       add-to-cart-sauce-labs-bolt-t-shirt
${fleece_jacket_add_to_cart_button}     add-to-cart-sauce-labs-fleece-jacket
${onesie_add_to_cart_button}            add-to-cart-sauce-labs-onesie
${red_tshirt_add_to_cart_button}        add-to-cart-test.allthethings()-t-shirt-(red)

# Remove button IDs
${backpack_remove_button}       remove-sauce-labs-backpack
${bike_light_remove_button}     remove-sauce-labs-bike-light
${bolt_tshirt_remove_button}    remove-sauce-labs-bolt-t-shirt
${fleece_jacket_remove_button}  remove-sauce-labs-fleece-jacket
${onesie_remove_button}         remove-sauce-labs-onesie
${red_tshirt_remove_button}     remove-test.allthethings()-t-shirt-(red)
${remove_button_text}           Remove

# Product detail page locators
${product_detail_add_to_cart_button}    id:add-to-cart
${remove_button}                        id:remove
${back_to_products_button}              id:back-to-products

# Navigation locators
${menu_button}      id:react-burger-menu-btn
${logout_button}    id:logout_sidebar_link

# All six add-to-cart button IDs as a list
@{ALL_PRODUCTS}
...    add-to-cart-sauce-labs-backpack
...    add-to-cart-sauce-labs-bike-light
...    add-to-cart-sauce-labs-bolt-t-shirt
...    add-to-cart-sauce-labs-fleece-jacket
...    add-to-cart-sauce-labs-onesie
...    add-to-cart-test.allthethings()-t-shirt-(red)

*** Keywords ***
Verify Product Page Is Opened
    [Documentation]    Assert the browser is on the inventory page.
    Location Should Be    ${inventory_url}
    Title Should Be    ${site_title}

Add Products To Cart
    [Documentation]    Click one or more add-to-cart buttons by ID and wait for each to flip to Remove.
    [Arguments]    @{products}
    FOR    ${product}    IN    @{products}
        Wait Until Element Is Visible    id:${product}
        Click Button    id:${product}
        ${remove_id}=    Replace String    ${product}    add-to-cart    remove
        Wait Until Element Is Visible    id:${remove_id}
    END

Verify Cart Badge Count Is
    [Documentation]    Assert the cart badge shows the expected count.
    [Arguments]    ${expected_count}
    Wait Until Element Is Visible    ${shopping_cart_badge}
    Element Text Should Be    ${shopping_cart_badge}    ${expected_count}

Verify Cart Badge Count Is 0
    [Documentation]    Assert the cart badge is absent (empty cart).
    Element Should Not Be Visible    ${shopping_cart_badge}

Verify Red T-Shirt Button Changed To Remove
    Element Text Should Be    id=${red_tshirt_remove_button}    ${remove_button_text}

Verify Sauce Labs Product Buttons Changed To Remove
    [Documentation]    Assert all five standard Sauce Labs product buttons show Remove.
    @{ids}=    Create List
    ...    ${backpack_remove_button}
    ...    ${bike_light_remove_button}
    ...    ${bolt_tshirt_remove_button}
    ...    ${fleece_jacket_remove_button}
    ...    ${onesie_remove_button}
    FOR    ${id}    IN    @{ids}
        Wait Until Element Is Visible    id=${id}
        Element Text Should Be    id=${id}    ${remove_button_text}
    END

Remove Sauce Labs Products From Cart
    [Documentation]    Remove all five standard Sauce Labs products and confirm each reverts to Add to Cart.
    FOR    ${remove_id}    ${add_id}    IN
    ...    ${backpack_remove_button}       ${backpack_add_to_cart_button}
    ...    ${bike_light_remove_button}     ${bike_light_add_to_cart_button}
    ...    ${bolt_tshirt_remove_button}    ${bolt_tshirt_add_to_cart_button}
    ...    ${fleece_jacket_remove_button}  ${fleece_jacket_add_to_cart_button}
    ...    ${onesie_remove_button}         ${onesie_add_to_cart_button}
        Click Button    id:${remove_id}
        Wait Until Element Is Visible    id:${add_id}
    END

Verify Product Name Sorting
    [Documentation]    Select a name-based sort option and assert the displayed list matches the expected order.
    [Arguments]    ${sort_option}    ${reverse}
    Select From List By Value    ${sort_dropdown}    ${sort_option}
    List Selection Should Be    ${sort_dropdown}    ${sort_option}
    ${names}=    Get Texts From Elements    ${product_name_items}
    ${sorted}=    Evaluate    sorted($names, reverse=$reverse)
    Should Be Equal    ${names}    ${sorted}

Verify Product Price Sorting
    [Documentation]    Select a price-based sort option and assert the displayed list matches the expected numeric order.
    [Arguments]    ${sort_option}    ${reverse}
    Select From List By Value    ${sort_dropdown}    ${sort_option}
    List Selection Should Be    ${sort_dropdown}    ${sort_option}
    ${prices}=    Get Texts From Elements    ${product_price_items}
    ${sorted}=    Evaluate    sorted($prices, key=lambda x: float(x.replace('$', '')), reverse=$reverse)
    Should Be Equal    ${prices}    ${sorted}

Click On Product Name At Product List
    [Documentation]    Click a product name link to navigate to its detail page.
    [Arguments]    ${product_name_label}
    Click Element    ${product_name_label}

Click On Product Image At Product List
    [Documentation]    Click a product image to navigate to its detail page.
    [Arguments]    ${product_image}
    Wait Until Element Is Visible    ${product_image}
    Click Element    ${product_image}

Verify Product Detail Page Is Opened
    [Documentation]    Assert the URL contains the product detail path and the displayed name matches.
    [Arguments]    ${expected_product_name}
    Location Should Contain    ${product_detail_url}
    Element Text Should Be    ${product_name_items}    ${expected_product_name}

Add Product To Cart From Product Detail Page
    [Documentation]    Click the Add to Cart button on the product detail page.
    Wait Until Element Is Visible    ${product_detail_add_to_cart_button}
    Click Button    ${product_detail_add_to_cart_button}

Click On Shopping Cart Icon
    [Documentation]    Click the cart icon and wait for the cart page to load.
    Wait Until Element Is Visible    ${shopping_cart_link}
    Click Element    ${shopping_cart_link}
    Wait Until Location Is    ${cart_url}

Click Remove Button On Cart Page
    [Documentation]    Remove one or more items from the cart page by their button IDs.
    [Arguments]    @{remove_button_ids}
    FOR    ${id}    IN    @{remove_button_ids}
        Wait Until Element Is Visible    id=${id}
        Execute JavaScript    document.getElementById('${id}').click()
    END

Click Remove Button On Product Detail Page
    [Documentation]    Click Remove on the product detail page and wait for Add to Cart to reappear.
    Wait Until Element Is Visible    ${remove_button}
    Click Button    ${remove_button}
    Wait Until Element Is Visible    ${product_detail_add_to_cart_button}

Verify Button Becomes Add To Cart On Product Detail Page
    Wait Until Element Is Visible    ${product_detail_add_to_cart_button}

Click Product Name from Cart Page
    [Documentation]    Click a product name link on the cart or overview page to open its detail page.
    [Arguments]    ${locator}
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Go Back To Product Page
    [Documentation]    Click Back to Products and assert navigation returned to the inventory page.
    Wait Until Element Is Visible    ${back_to_products_button}
    Click Button    ${back_to_products_button}
    Wait Until Location Is    ${inventory_url}
    Title Should Be    ${site_title}

Click Logout Button
    [Documentation]    Open the burger menu and click Logout to return to the login page.
    Wait Until Element Is Visible    ${menu_button}
    Click Button    ${menu_button}
    Wait Until Element Is Visible    ${logout_button}
    Click Element    ${logout_button}
    Location Should Be    ${base_url}
