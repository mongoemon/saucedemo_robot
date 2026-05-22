# Robot Framework Locator Guide

This guide explains how to find, compare, and write locators for Robot Framework with SeleniumLibrary.

## What A Locator Is

A locator tells SeleniumLibrary which HTML element to interact with.

Example Robot keyword:

```robot
Input Text    id=user-name    standard_user
```

Here, `id=user-name` is the locator.

## How To Find Locators From HTML

Open the web page in a browser, right-click the element, then choose `Inspect`.

You will see HTML like this:

```html
<input
  id="user-name"
  name="user-name"
  data-test="username"
  placeholder="Username"
/>
```

From this HTML, you can create several possible locators:

```robot
id=user-name
name=user-name
css=[data-test="username"]
css=input[placeholder="Username"]
link:Sauce Labs Backpack
xpath=//input[@id="user-name"]
```

The best locator is usually the simplest stable one:

```robot
id=user-name
```

## Common Locator Types

### ID Locator

HTML:

```html
<input id="user-name" />
```

Robot:

```robot
Input Text    id=user-name    standard_user
```

Use `id` when it is unique and stable. This is usually the best choice.

### Name Locator

HTML:

```html
<input name="password" />
```

Robot:

```robot
Input Text    name=password    secret_sauce
```

Use `name` when there is no good `id`.

### CSS Locator

HTML:

```html
button data-test="login-button" id="login-button">Login</button>
```

Robot:

```robot
Click Button    css=[data-test="login-button"]
```

CSS locators are very useful for `data-test`, `data-testid`, classes, and attributes.

More CSS examples:

```robot
css=.error-message-container
css=input[placeholder="Username"]
css=button[type="submit"]
css=[data-test="error"]
```

### Link Locator

HTML:

```html
<a href="/inventory-item.html?id=4">
  <div>Sauce Labs Backpack</div>
</a>
```

Robot:

```robot
Element Text Should Be    link:Sauce Labs Backpack    Sauce Labs Backpack
Click Link                link:Sauce Labs Backpack
```

Use `link:` when the target is a real link and the visible link text is stable. This is useful for product names on SauceDemo because each product name is a clickable link.

Good product-name locator variables:

```robot
${BACKPACK_NAME_LABEL}      link:Sauce Labs Backpack
${BIKE_LIGHT_NAME_LABEL}    link:Sauce Labs Bike Light
```

Do not use `link:` for buttons like `Add to cart` or `Remove`; those are buttons, so use `id`, `data-test`, or CSS instead.

### XPath Locator

HTML:

```html
button id="login-button">Login</button>
```

Robot:

```robot
Click Button    xpath=//button[@id="login-button"]
```

XPath is powerful, but it can become fragile. Use it when `id`, `name`, or CSS cannot express the target clearly.

Avoid brittle XPath like:

```robot
xpath=/html/body/div/div/div/form/input[1]
```

Prefer stable XPath like:

```robot
xpath=//button[@data-test="login-button"]
```

## Locator Quality Comparison

Given this HTML:

```html
<input
  id="user-name"
  name="user-name"
  class="input_error form_input"
  data-test="username"
  placeholder="Username"
/>
```

Locator options:

```robot
id=user-name
css=[data-test="username"]
name=user-name
css=input[placeholder="Username"]
css=.input_error
xpath=/html/body/div/div/div/form/input[1]
```

Recommended order:

1. `id=user-name`
2. `css=[data-test="username"]`
3. `name=user-name`
4. `css=input[placeholder="Username"]`
5. `css=.input_error`
6. `xpath=/html/body/div/div/div/form/input[1]`

Reason:

- `id` is usually unique and readable.
- `data-test` is usually created for automation and is stable.
- `name` is readable but may not always be unique.
- `placeholder` can change when UI text changes.
- `class` can change when styling changes.
- absolute XPath breaks easily when HTML layout changes.

## SauceDemo Login Page Examples

Typical SauceDemo login HTML looks similar to this:

```html
<input id="user-name" data-test="username" placeholder="Username" />
<input id="password" data-test="password" placeholder="Password" />
<input id="login-button" data-test="login-button" type="submit" value="Login" />
<h3 data-test="error">Epic sadface: Username is required</h3>
```

Good Robot locators:

```robot
${username_input}    id:user-name
${password_input}    id:password
${login_button}      id:login-button
${error_locator}     css:[data-test="error"]
```

Usage:

```robot
Input Text              ${username_input}    standard_user
Input Text              ${password_input}    secret_sauce
Click Button            ${login_button}
Page Should Contain     Epic sadface: Username is required
```

## Where To Keep Locators

Keep locators in the resource file for the page they belong to.

Example — locators for the login page live in:

```text
resource/web/login_page.resource
```

```robot
*** Variables ***
${username_input}    id:user-name
${password_input}    id:password
${login_button}      id:login-button
${error_locator}     css:[data-test="error"]
```

The page keyword file uses those variables directly:

```robot
*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}
```

Test files never reference locators directly. They call page keywords, which resolve locators internally.

For locators shared across every page (such as the cart badge visible on all pages), define them in `resource/web/common.resource` so each page resource inherits them automatically.

## How To Test A Locator In Browser DevTools

In Chrome DevTools, open the `Console` tab.

For CSS:

```javascript
document.querySelector('[data-test="error"]')
```

For multiple CSS matches:

```javascript
document.querySelectorAll('input')
```

For XPath:

```javascript
$x('//button[@id="login-button"]')
```

If the command returns the element you expect, the locator is likely valid.

## Pause From Chrome Console

When an element disappears quickly and you want to pause the current browser state, use Chrome DevTools.

### Manual Pause

Open DevTools, then go to the `Sources` tab and click the pause button.

You can also run this in the `Console` tab:

```javascript
debugger
```

This pauses JavaScript execution if DevTools is open.

### Pause After A Delay

If the page changes too fast, run this in the Console before triggering the action:

```javascript
setTimeout(() => { debugger }, 3000)
```

This pauses after 3 seconds.

Example workflow:

1. Open Chrome DevTools.
2. Go to the `Console` tab.
3. Run:

```javascript
setTimeout(() => { debugger }, 3000)
```

4. Trigger the action in the page.
5. Chrome pauses after 3 seconds.
6. Inspect the HTML in the `Elements` tab.

### Pause When An Element Changes

If a tag disappears, use a DOM breakpoint.

Steps:

1. Open DevTools.
2. Go to the `Elements` tab.
3. Right-click the parent element.
4. Select `Break on`.
5. Choose `Subtree modifications`.

Chrome will pause when a child element is added, removed, or changed.

This is useful when a locator works for a moment, then the element disappears.

### Check If The Element Exists

CSS example:

```javascript
document.querySelector('[data-test="error"]')
```

XPath example:

```javascript
$x('//h3[@data-test="error"]')
```

If the result is `null` or an empty array, the element is not currently in the DOM.

### Watch For Element Removal

You can use this Console snippet to log when an element disappears:

```javascript
const target = document.querySelector('[data-test="error"]');
const observer = new MutationObserver(() => {
  if (target && !document.body.contains(target)) {
    console.log('Element was removed');
    debugger;
  }
});
observer.observe(document.body, { childList: true, subtree: true });
```

After running it, trigger the page action. Chrome pauses when the target element is removed.

## How To Test A Locator In Robot Framework

Use a specific assertion:

```robot
Element Should Be Visible    ${USERNAME_INPUT}
```

Or temporarily log/debug:

```robot
Wait Until Element Is Visible    ${LOGIN_BUTTON}
Click Button                     ${LOGIN_BUTTON}
```

If the locator is wrong, SeleniumLibrary usually fails with a message like:

```text
Element with locator 'id=wrong-id' not found.
```

## Temporary Pause For Locator Investigation

When an HTML tag or element disappears and you need time to inspect the browser manually, temporarily pause the test.

Simple pause:

```robot
Sleep    10s
```

Longer pause while debugging:

```robot
Sleep    60s
```

Example:

```robot
Open Login Page
Sleep    60s
Input Text    ${USERNAME_INPUT}    standard_user
```

During the pause, inspect the page with browser DevTools and check whether the element exists, changed attribute, or is hidden.

For interactive debugging, Robot Framework also supports `Pause Execution` from the `Dialogs` library:

```robot
*** Settings ***
Library    Dialogs

*** Keywords ***
Debug Current Page
    Pause Execution    Inspect the browser and click OK to continue.
```

Use this only for local debugging, not committed test code or CI runs.

Useful debug commands:

```robot
Capture Page Screenshot
Log Source
```

Example:

```robot
Wait Until Element Is Visible    ${LOGIN_BUTTON}    10s
Capture Page Screenshot
Log Source
```

Remove temporary `Sleep`, `Pause Execution`, and `Log Source` steps after the locator is fixed.

## Locator Decision Checklist

When choosing a locator, ask:

- Is it unique on the page?
- Is it easy to read?
- Is it stable if layout or styling changes?
- Does it avoid visible text that may change?
- If using `link:`, is the text a stable visible link label?
- Does it avoid absolute HTML position?
- Can another tester understand it quickly?

## Preferred Locator Strategy

Use this order most of the time:

```text
1. id
2. data-test or data-testid with css
3. name
4. link text with `link:` when the element is a stable named link
5. stable CSS selector
6. stable XPath
7. text-based or absolute XPath only as a last resort
```

## Common Mistakes

Avoid absolute XPath:

```robot
xpath=/html/body/div/div/div/form/input[1]
```

Avoid styling-only classes when better attributes exist:

```robot
css=.btn_action
```

Avoid broad locators:

```robot
css=input
```

Avoid putting locators directly in test cases:

```robot
TC_Login_001
    Input Text    id=user-name    standard_user
```

Prefer page keyword usage:

```robot
TC_Login_001
    Login With Credentials    standard_user    secret_sauce
```

## Good Locator Variable Example

Locators live in the page resource file alongside the keywords that use them:

```robot
*** Variables ***
${username_input}    id:user-name
${password_input}    id:password
${login_button}      id:login-button
${error_locator}     css:[data-test="error"]
```

## Good Page Keyword Example

```robot
*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}

Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Page Should Contain    ${expected}
    END
```

This keeps the test readable and keeps HTML details out of the test script.
