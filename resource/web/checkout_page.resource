*** Settings ***
Resource    ${CURDIR}/common.resource

*** Variables ***
# Checkout info form locators
${first_name_input}     id:first-name
${last_name_input}      id:last-name
${postal_code_input}    id:postal-code
${continue_button}      id:continue
${cancel_button}        id:cancel

# Checkout info test data
${first_name}           QA_firstname
${last_name}            QA_lastname
${postal_code}          51000

# Checkout info error locators and messages
${error_locator}              css:[data-test="error"]
${error_firstname_message}    Error: First Name is required
${error_lastname_message}     Error: Last Name is required
${error_postalcode_message}   Error: Postal Code is required

# Checkout overview locators
${payment_info_locator}       css:[data-test="payment-info-value"]
${shipping_info_locator}      css:[data-test="shipping-info-value"]
${subtotal_text_locator}      css:[data-test="subtotal-label"]
${tax_text_locator}           css:[data-test="tax-label"]
${total_text_locator}         css:[data-test="total-label"]
${checkout_complete_locator}  css:[data-test="title"]
${thank_you_message_locator}  css:[data-test="complete-header"]
${finish_button}              id:finish

# Checkout overview expected values
${payment_info_value}         SauceCard #31337
${shipping_info_value}        Free Pony Express Delivery!
${checkout_complete_message}  Checkout: Complete!
${thank_you_message}          Thank you for your order!

*** Keywords ***
Submit User Information
    [Documentation]    Fill in the checkout info form and proceed to the overview page.
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}
    Wait Until Element Is Visible    ${first_name_input}
    Wait Until Element Is Enabled    ${first_name_input}
    Wait Until Element Is Visible    ${last_name_input}
    Wait Until Element Is Enabled    ${last_name_input}
    Wait Until Element Is Visible    ${postal_code_input}
    Wait Until Element Is Enabled    ${postal_code_input}
    Input Text    ${first_name_input}    ${first_name}
    Input Text    ${last_name_input}     ${last_name}
    Input Text    ${postal_code_input}   ${postal_code}
    Wait Until Element Is Enabled    ${continue_button}
    Click Button    ${continue_button}

Click Cancel Button
    [Documentation]    Click Cancel on the checkout info page and assert navigation back to the cart.
    Wait Until Element Is Visible    ${cancel_button}
    Wait Until Element Is Enabled    ${cancel_button}
    Click Button    ${cancel_button}
    Location Should Be    ${cart_url}

Verify Checkout Overview Page Is Opened
    [Documentation]    Assert the browser is on the checkout overview page.
    Location Should Be    ${checkout_overview_url}
    Title Should Be      ${site_title}

Verify Checkout Display Correct Information
    [Documentation]    Assert payment info, shipping info, and that total equals subtotal + tax.
    Element Text Should Be    ${payment_info_locator}    ${payment_info_value}
    Element Text Should Be    ${shipping_info_locator}   ${shipping_info_value}
    ${subtotal_text}=    Get Text    ${subtotal_text_locator}
    ${tax_text}=         Get Text    ${tax_text_locator}
    ${total_text}=       Get Text    ${total_text_locator}
    ${subtotal}=         Evaluate    float("${subtotal_text}".replace("Item total: $", ""))
    ${tax}=              Evaluate    float("${tax_text}".replace("Tax: $", ""))
    ${total}=            Evaluate    float("${total_text}".replace("Total: $", ""))
    ${expected_total}=   Evaluate    round(${subtotal} + ${tax}, 2)
    Should Be Equal As Numbers    ${expected_total}    ${total}

Click Finish Button
    [Documentation]    Click Finish and assert navigation to the checkout complete page.
    Wait Until Element Is Visible    ${finish_button}
    Wait Until Element Is Enabled    ${finish_button}
    Click Button    ${finish_button}
    Location Should Be    ${checkout_complete_url}

Verify Checkout Complete Page Displays Correct Information
    [Documentation]    Assert the completion page shows the success title, thank-you text, and no cart badge.
    Element Text Should Be    ${checkout_complete_locator}    ${checkout_complete_message}
    Element Text Should Be    ${thank_you_message_locator}    ${thank_you_message}
    Element Should Not Be Visible    ${shopping_cart_badge}

Click Cancel Button From Checkout Overview Page
    [Documentation]    Click Cancel on the overview page and assert navigation back to the inventory page.
    Wait Until Element Is Visible    ${cancel_button}
    Wait Until Element Is Enabled    ${cancel_button}
    Click Button    ${cancel_button}
    Location Should Be    ${inventory_url}
