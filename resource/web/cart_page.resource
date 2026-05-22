*** Settings ***
Resource    ${CURDIR}/product_page.resource

*** Variables ***
# Cart page action locators
${continue_shopping_button}    id:continue-shopping
${checkout_button}             id:checkout

# Expected product descriptions
${backpack_desc}        carry.allTheThings() with the sleek, streamlined Sly Pack that melds uncompromising style with unequaled laptop and tablet protection.
${bike_light_desc}      A red light isn't the desired state in testing but it sure helps when riding your bike at night. Water-resistant with 3 lighting modes, 1 AAA battery included.
${bolt_tshirt_desc}     Get your testing superhero on with the Sauce Labs bolt T-shirt. From American Apparel, 100% ringspun combed cotton, heather gray with red bolt.
${fleece_jacket_desc}   It's not every day that you come across a midweight quarter-zip fleece jacket capable of handling everything from a relaxing day outdoors to a busy day at the office.

# Expected product prices
${backpack_price}       $29.99
${bike_light_price}     $9.99
${bolt_tshirt_price}    $15.99
${fleece_jacket_price}  $49.99

*** Keywords ***
Get Cart Item Details
    [Documentation]    Return (names, descriptions, prices, count) for all items currently displayed in the cart.
    ${names}=     Get Texts From Elements    ${product_name_items}
    ${descs}=     Get Texts From Elements    ${product_desc_items}
    ${prices}=    Get Texts From Elements    ${product_price_items}
    ${count}=     Get Length    ${prices}
    RETURN    ${names}    ${descs}    ${prices}    ${count}

Verify 4 Items In Cart
    [Documentation]    Assert the cart shows the four standard backpack/light/shirt/jacket items with correct details.
    [Arguments]    ${actual_names}    ${actual_descs}    ${actual_prices}
    ${expected_names}=     Create List    ${backpack_name}    ${bike_light_name}    ${bolt_tshirt_name}    ${fleece_jacket_name}
    ${expected_descs}=     Create List    ${backpack_desc}    ${bike_light_desc}    ${bolt_tshirt_desc}    ${fleece_jacket_desc}
    ${expected_prices}=    Create List    ${backpack_price}    ${bike_light_price}    ${bolt_tshirt_price}    ${fleece_jacket_price}
    Should Be Equal    ${actual_names}     ${expected_names}
    Should Be Equal    ${actual_descs}     ${expected_descs}
    Should Be Equal    ${actual_prices}    ${expected_prices}

Verify Single Item In Cart
    [Documentation]    Assert the cart shows only the backpack with correct details.
    [Arguments]    ${actual_names}    ${actual_descs}    ${actual_prices}
    ${expected_names}=     Create List    ${backpack_name}
    ${expected_descs}=     Create List    ${backpack_desc}
    ${expected_prices}=    Create List    ${backpack_price}
    Should Be Equal    ${actual_names}     ${expected_names}
    Should Be Equal    ${actual_descs}     ${expected_descs}
    Should Be Equal    ${actual_prices}    ${expected_prices}

Click Continue Shopping Button
    [Documentation]    Click Continue Shopping and assert navigation back to the inventory page.
    Click Button    ${continue_shopping_button}
    Wait Until Location Is    ${inventory_url}

Click Checkout Button
    [Documentation]    Click the Checkout button and assert navigation to the checkout info page.
    Click Button    ${checkout_button}
    Wait Until Location Is    ${checkout_info_url}
