# Solid Page Object Model Guide For Robot Framework

This guide explains what a solid Page Object Model means in a Robot Framework web automation project.

## What POM Means

Page Object Model separates test intent from browser implementation details.

In Robot Framework, that means:

- test files describe scenarios and supply data
- page resource files own the interaction keywords for one page
- locators, variables, and keywords for each page live together in one resource file
- a shared common file holds browser setup and cross-page utilities

The goal is that a test case should read like a user workflow, not like Selenium instructions.

## Recommended Structure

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
      common.resource         ← SeleniumLibrary import, global URLs, utility keywords
      login_page.resource     ← locators + variables + keywords for the login page
      product_page.resource   ← locators + variables + keywords for the inventory page
      cart_page.resource      ← locators + variables + keywords for the cart page
      checkout_page.resource  ← locators + variables + keywords for all checkout steps
```

Each page has **one resource file**. Locators, variables, and keywords for that page are co-located in the same file. There is no separate `variable/` or `locator/` subdirectory.

`common.resource` is the only file that imports `SeleniumLibrary` directly. Every page resource file imports `common.resource` to inherit it.

## Responsibility Rules

### Test Files

Test files should contain:

- test case names
- scenario data
- templates
- high-level workflow calls
- tags
- setup and teardown configuration

Example:

```robot
*** Settings ***
Resource         ${CURDIR}/../../resource/web/login_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        login

*** Test Cases ***
TC_Login_001 - Verify login with valid credentials
    [Tags]    smoke    positive
    [Template]    Login Template
    ${standard_user}    ${valid_password}    ${success}
```

Test files should not contain:

- `Input Text`
- `Click Button`
- `Click Element`
- raw locators like `id:user-name`
- repeated URLs
- long XPath expressions

### Page Resource Files

Each page resource file represents one page or one major screen. It should contain:

- locator variables
- test-data variables (credentials, expected messages, display values)
- page-level keywords (actions and assertions)

Example — `resource/web/login_page.resource`:

```robot
*** Settings ***
Resource    ${CURDIR}/common.resource

*** Variables ***
${username_input}           id:user-name
${password_input}           id:password
${login_button}             id:login-button
${standard_user}            standard_user
${valid_password}           secret_sauce
${error_invalid_login}      Epic sadface: Username and password do not match any user in this service

*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}
```

Keeping locators, variables, and keywords in the same file means a developer working on the login page only needs to open one file.

### Common Resource File

`common.resource` is imported by every page resource file. It holds:

- the `SeleniumLibrary` import (so page files do not need to repeat it)
- global URLs used by more than one page
- globally visible UI elements (e.g., the cart badge present on all pages)
- reusable utility keywords (e.g., collecting text from a list of elements)

## Solid Test Example

Test file (`test_script/web/login.robot`):

```robot
*** Settings ***
Resource         ${CURDIR}/../../resource/web/login_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        login

*** Test Cases ***
TC_Login_001 - Verify login with valid credentials
    [Tags]    smoke    positive
    [Template]    Login Template
    ${standard_user}    ${valid_password}    ${success}

TC_Login_004 - Verify login with invalid username
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${valid_password}    ${error_invalid_login}
```

Page resource file (`resource/web/login_page.resource`):

```robot
*** Settings ***
Resource    ${CURDIR}/common.resource

*** Variables ***
${username_input}           id:user-name
${password_input}           id:password
${login_button}             id:login-button
${standard_user}            standard_user
${valid_password}           secret_sauce
${success}                  success
${error_invalid_login}      Epic sadface: Username and password do not match any user in this service

*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}

Verify Login Success
    Location Should Be    ${inventory_url}
    Title Should Be       ${site_title}

Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Page Should Contain    ${expected}
    END
```

## Signs Of A Solid POM

A solid POM has these traits:

- test cases are readable without knowing Selenium
- each page has its own resource file
- locators are not hardcoded inside test cases
- URLs and expected messages are not duplicated across files
- browser cleanup is handled by teardown, not by each keyword
- assertions target specific elements when possible
- resource paths are relative, not absolute
- keyword names describe user behavior
- test data is easy to scan
- changes to one page rarely require edits to unrelated test or resource files

## Signs The POM Is Weak

Common warning signs:

```robot
Input Text      id:user-name    standard_user
Click Button    id:login-button
```

inside a test case.

Other warning signs:

- one large resource file contains keywords for every page
- the same URL or error message is defined in multiple files
- tests use absolute paths like `D:\project\resource\file.resource`
- page assertions use only broad checks like `Page Should Contain`
- tests use many `Sleep` statements instead of explicit waits
- browser cleanup depends on the last keyword succeeding

## Recommended Assertion Style

Prefer specific assertions:

```robot
Element Text Should Be    ${ERROR_MESSAGE}    ${expected_message}
Location Should Be        ${INVENTORY_PAGE_URL}
Title Should Be           ${WEB_TITLE}
```

Use broad assertions only when a specific element does not matter:

```robot
Page Should Contain    Products
```

For error messages, specific element assertions are usually better because they verify the correct part of the page.

## Recommended Locator Style

Prefer stable locators:

```robot
id=user-name
css=[data-test="error"]
```

Avoid fragile locators when possible:

```robot
xpath=/html/body/div/div/div/form/input[1]
```

Use XPath only when there is no stable `id`, `name`, or CSS attribute.

## POM Review Checklist

Use this checklist when reviewing a Robot Framework suite:

- Can the test case be understood without opening the page resource file?
- Are SeleniumLibrary keywords only used inside resource files, not in test files?
- Does each page have its own resource file?
- Are locators stored in the page resource file, not inside test cases?
- Are expected messages and test data stored as variables?
- Is `Test Setup` / `Test Teardown` used for browser open and close?
- Are resource imports relative (using `${CURDIR}`)?
- Are keyword names written as user actions?
- Are assertions specific to elements rather than broad page-level checks?
- Is the same URL, message, or locator defined in only one place?

## Practical Rating Guide

Use this rough scale:

```text
3/10  Tests are mostly raw Selenium steps.
5/10  Some reusable keywords exist, but structure is mixed.
7/10  Test and page layers are separated, but locators/assertions still need cleanup.
8/10  Clear POM with page files, variables, locators, teardown, and readable tests.
9/10  Strong POM with consistent naming, reusable flows, stable waits, and low duplication.
10/10 Rare. Usually requires mature conventions, good reporting, CI integration, and broad page coverage.
```

For most real projects, an 8/10 or 9/10 structure is already strong and maintainable.
