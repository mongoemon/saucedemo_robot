# Robot Framework Common Structure And Keywords

This guide explains the Robot Framework syntax and keywords that are commonly used in web test automation projects.

## Common File Sections

Robot Framework files are usually divided into sections.

```robot
*** Settings ***
*** Variables ***
*** Test Cases ***
*** Keywords ***
```

## Settings Section

The `*** Settings ***` section defines imports and suite-level configuration.

Common settings:

```robot
*** Settings ***
Library         SeleniumLibrary
Resource        ${CURDIR}/../../resource/web/login_page.resource
Test Setup      Open Login Page
Test Teardown   Close Browser
```

Frequently used settings:

- `Library`: imports an external Robot Framework library.
- `Resource`: imports another `.robot` or `.resource` file that contains variables or keywords.
- `Suite Setup`: runs once before all test cases in the file.
- `Suite Teardown`: runs once after all test cases in the file.
- `Test Setup`: runs before each test case.
- `Test Teardown`: runs after each test case.
- `Test Template`: applies one keyword as a template for multiple test cases.

## Variables Section

The `*** Variables ***` section stores reusable values.

```robot
*** Variables ***
${BROWSER}      Chrome
${URL}          https://www.saucedemo.com/
${USERNAME}     standard_user
${PASSWORD}     secret_sauce
```

Common variable types:

```robot
${SCALAR}       single value
@{LIST}         item1    item2    item3
&{DICT}         key=value    another=value
```

Good uses for variables:

- URLs
- browser names
- usernames and passwords for test accounts
- expected messages
- locators
- timeout values

## Test Cases Section

The `*** Test Cases ***` section contains the actual test scenarios.

Example:

```robot
*** Test Cases ***
TC_Login_001 - Login With Valid Credentials
    Open Login Page
    Login With Credentials    standard_user    secret_sauce
    Verify Login Success
```

A test case should describe what is being tested, not how Selenium clicks every element. The low-level browser actions should usually live in page keyword files.

## Keywords Section

The `*** Keywords ***` section defines reusable actions.

Example:

```robot
*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     id=user-name    ${username}
    Input Text     id=password     ${password}
    Click Button   id=login-button
```

Frequently used keyword features:

```robot
[Arguments]       ${username}    ${password}
[Documentation]   Logs in with a username and password.
[Tags]            smoke    login
```

## Test Templates

Test templates are useful when many test cases run the same flow with different data.

```robot
*** Test Cases ***
TC_Login_001 - Valid Login
    [Template]    Login Template
    standard_user    secret_sauce    success

TC_Login_002 - Invalid Login
    [Template]    Login Template
    invalid_user    secret_sauce    Epic sadface: Username and password do not match any user in this service

*** Keywords ***
Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Open Login Page
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Verify Error Message    ${expected}
    END
```

## Common Built-In Keywords

Robot Framework includes built-in keywords that do not require SeleniumLibrary.

Common examples:

```robot
Log                         Hello
Log To Console              Running login test
Should Be Equal             ${actual}    ${expected}
Should Contain              ${text}      expected text
Set Variable                value
Run Keyword If              ${condition}    Some Keyword
Sleep                       1s
Fail                        Custom failure message
```

Modern Robot Framework also supports native control flow:

```robot
IF    '${status}' == 'success'
    Log    Login passed
ELSE
    Log    Login failed
END
```

Loops:

```robot
FOR    ${item}    IN    item1    item2    item3
    Log    ${item}
END
```

## Common SeleniumLibrary Keywords

SeleniumLibrary is used for browser automation.

Browser keywords:

```robot
Open Browser        ${URL}    ${BROWSER}
Go To               ${URL}
Reload Page
Close Browser
Close All Browsers
Maximize Browser Window
Set Selenium Timeout    10s
```

Input and click keywords:

```robot
Input Text          ${USERNAME_INPUT}    ${username}
Input Password      ${PASSWORD_INPUT}    ${password}
Click Button        ${LOGIN_BUTTON}
Click Element       ${SOME_ELEMENT}
Clear Element Text  ${TEXT_FIELD}
```

### Click Button

`Click Button` is the normal SeleniumLibrary keyword for clicking a real HTML button.

Use it first when the target is a native `<button>` element and the page responds correctly to Selenium clicks:

```robot
${LOGIN_BUTTON}    id=login-button

Click Button       ${LOGIN_BUTTON}
```

Good use cases:

- login button
- submit button
- a native product button when Selenium clicks update the UI correctly

Example from a page keyword:

```robot
Add Red T-Shirt To Cart
    Wait Until Element Is Visible    ${red_tshirt_add_to_cart_button}
    Click Button                     ${red_tshirt_add_to_cart_button}
```

### Click Element

`Click Element` is a more general keyword. Use it when the locator does not target a real HTML `<button>`, or when `Click Button` appears to succeed but the page state still does not change.

It works for:

- links
- custom controls rendered as `div`, `span`, or other non-button elements
- styled buttons that are not actual `<button>` tags
- cases where the page needs a generic click action

Example:

```robot
Click Element    ${backpack_add_to_cart_button}
```

Avoid using the old `Click Button By Id` helper pattern. If a normal click passes but the UI does not update as expected, prefer `Click Element` and assert the resulting state with explicit wait keywords.

### Execute JavaScript

`Execute JavaScript` runs JavaScript code directly in the browser. Use it when Selenium click methods (`Click Button`, `Click Element`) fail to trigger the expected page behavior, even though they appear to succeed.

**Why use JavaScript instead of Selenium clicks?**

Selenium clicks simulate user interactions through the browser's event system, but some modern web applications use:
- Complex event handlers that don't respond to simulated clicks
- JavaScript frameworks that intercept and modify click events
- Custom controls that require direct DOM manipulation
- Race conditions where the page state changes asynchronously

JavaScript execution bypasses these issues by directly calling the element's click method in the browser's JavaScript engine.

Example:

```robot
# Instead of:
Click Element    id=add-to-cart-sauce-labs-backpack

# Use:
Execute JavaScript    document.getElementById('add-to-cart-sauce-labs-backpack').click()
```

**When to use Execute JavaScript:**
- When `Click Element` reports success but the UI doesn't update
- For buttons that use complex JavaScript event handling
- When dealing with single-page applications (SPAs) that manage state in JavaScript
- For elements that require direct DOM interaction

**Best practices:**
- Only use when Selenium clicks fail
- Combine with proper waits to ensure the action completes
- Test both approaches to confirm JavaScript is actually needed
- Document why JavaScript execution was chosen over Selenium clicks

Wait keywords:

```robot
Wait Until Page Contains         Products
Wait Until Element Is Visible    ${LOGIN_BUTTON}
Wait Until Element Is Enabled    ${LOGIN_BUTTON}
Wait Until Location Is           ${EXPECTED_URL}
```

Assertion keywords:

```robot
Page Should Contain          Products
Page Should Not Contain      Error
Element Should Be Visible    ${ERROR_MESSAGE}
Element Text Should Be       ${ERROR_MESSAGE}    ${expected_message}
Location Should Be           ${EXPECTED_URL}
Title Should Be              Swag Labs
```

## Common Locator Formats

SeleniumLibrary supports several locator strategies.

```robot
id=user-name
name=username
css=[data-test="error"]
xpath=//button[@id="login-button"]
class=btn_action
link:Sauce Labs Backpack
partial link=Prod
```

Preferred locator order for maintainability:

1. `id=...`
2. `css=[data-test="..."]`
3. `name=...`
4. `link:...` for stable visible link text, such as product names
5. stable `css=...`
6. `xpath=...` only when needed

For a deeper guide on how to inspect HTML and compare locator choices, see [ROBOT_LOCATOR_GUIDE.md](ROBOT_LOCATOR_GUIDE.md).

## Recommended POM Structure

A practical Robot Framework POM structure using one resource file per page:

```text
project/
  test_script/
    web/
      login.robot
      product.robot
      cart.robot
      checkout.robot
      E2E.robot
  resource/
    web/
      common.resource         ← SeleniumLibrary, global URLs, utility keywords
      login_page.resource     ← locators + variables + keywords for the login page
      product_page.resource   ← locators + variables + keywords for the inventory page
      cart_page.resource      ← locators + variables + keywords for the cart page
      checkout_page.resource  ← locators + variables + keywords for checkout steps
```

Responsibilities:

- Test files contain scenarios and test data only. No raw Selenium calls.
- Page resource files contain locators, page variables, and page-level keywords.
- `common.resource` imports SeleniumLibrary once and provides global URLs and reusable utilities.
- Page resource files import `common.resource` to inherit SeleniumLibrary and global variables.

## Good Test Case Style

Prefer readable business flow:

```robot
TC_Login_001 - Login With Valid Credentials
    Open Login Page
    Login With Credentials    standard_user    secret_sauce
    Verify Login Success
```

Avoid putting low-level Selenium steps directly in the test case:

```robot
TC_Login_001 - Login With Valid Credentials
    Open Browser    https://www.saucedemo.com/    Chrome
    Input Text      id=user-name    standard_user
    Input Text      id=password     secret_sauce
    Click Button    id=login-button
```

The second style works, but it becomes hard to maintain when the project grows.

## Naming Guidelines

Good keyword names describe user behavior:

```robot
Open Login Page
Login With Credentials
Verify Login Success
Verify Error Message
Add Product To Cart
Checkout With Customer Information
```

Good variable names are clear and consistent:

```robot
${BROWSER_NAME}
${BASE_URL}
${LOGIN_BUTTON}
${ERROR_INVALID_LOGIN}
```

Use one naming style across the project. Uppercase is common for shared constants and locators.

## Common Mistakes

- Hardcoding absolute resource paths like `D:\project\resource\file.resource`.
- Duplicating the same variable in multiple files.
- Mixing Selenium actions directly into test cases.
- Putting all keywords for every page into one large file.
- Using `Sleep` instead of explicit waits.
- Using broad assertions like `Page Should Contain` when a specific element assertion is available.
- Forgetting `Test Teardown`, causing browsers to stay open after failed tests.

## Quick Reading Checklist

When reviewing a Robot Framework test, check:

- Does the test file read like a user scenario?
- Are Selenium actions hidden inside page keywords?
- Are resource paths relative and portable?
- Are variables and locators not duplicated?
- Are waits and assertions specific enough?
- Is browser cleanup handled by teardown?
- Are test cases data-driven only when it improves readability?
