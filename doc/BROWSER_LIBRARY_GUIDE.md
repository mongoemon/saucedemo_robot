# Browser Library vs SeleniumLibrary — Side-by-Side Guide

This guide compares the Robot Framework **Browser library** (Playwright-based) against **SeleniumLibrary** (Selenium/WebDriver-based) using the SauceDemo login suite as a concrete example. Both suites run the identical 10 test cases and produce identical results.

**Files compared:**

| Layer | SeleniumLibrary | Browser library |
|---|---|---|
| Resource | `resource/web/login_page.resource` | `resource/web/login_page_browser.resource` |
| Test suite | `test_script/web/login.robot` | `test_script/web/login_browser.robot` |

The test file (`login_browser.robot`) is word-for-word identical to `login.robot`. All differences are in the resource file.

---

## Benchmark

Both suites were run against the live SauceDemo site on the same machine:

| | SeleniumLibrary | Browser library |
|---|---|---|
| Tests passed | 10 / 10 | 10 / 10 |
| Total time | 39.0 s | 19.1 s |
| Per test | 3.9 s | 1.9 s |
| **Speed** | — | **~2× faster** |

---

## 1. Library Import

**SeleniumLibrary** — imported once in `common.resource`; all page resources inherit it via `Resource` chain.

```robot
*** Settings ***
Library    SeleniumLibrary
Library    Collections
```

**Browser library** — imported directly in the page resource file. No shared common file needed for basic usage.

```robot
*** Settings ***
Library    Browser
```

---

## 2. Browser Setup

This is the biggest practical difference. SeleniumLibrary requires manual ChromeOptions configuration to suppress password-manager pop-ups that appear on SauceDemo. Browser library creates an isolated context by default, so those pop-ups never appear.

**SeleniumLibrary** (`common.resource`) — 15 lines:

```robot
Open Login Page
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    ${prefs}=    Create Dictionary
    ...    credentials_enable_service=${False}
    ...    profile.password_manager_enabled=${False}
    ...    profile.password_manager_leak_detection=${False}
    ...    autofill.profile_enabled=${False}
    ...    autofill.credit_card_enabled=${False}
    Call Method    ${chrome_options}    add_experimental_option    prefs    ${prefs}
    ${arg1}=    Set Variable    --disable-features=PasswordLeakDetection
    ${arg2}=    Set Variable    --disable-save-password-bubble
    ${arg3}=    Set Variable    --incognito
    Call Method    ${chrome_options}    add_argument    ${arg1}
    Call Method    ${chrome_options}    add_argument    ${arg2}
    Call Method    ${chrome_options}    add_argument    ${arg3}
    Open Browser    ${base_url}    ${browser}    options=${chrome_options}
    Maximize Browser Window
```

**Browser library** — 3 lines:

```robot
Open Login Page
    New Browser    chromium    headless=False
    New Context
    New Page       ${base_url}
```

`New Context` creates a fresh, isolated browser context — no cookies, no storage, no saved passwords shared between tests. It is functionally equivalent to incognito mode without requiring any flags.

### Browser → Context → Page

Browser library uses a three-level hierarchy:

```
New Browser    ← creates the browser process (chromium / firefox / webkit)
    New Context    ← creates an isolated session (like a separate user profile)
        New Page   ← opens a tab within that context
```

Multiple contexts within the same browser can run in parallel without interfering with each other. SeleniumLibrary has no equivalent concept.

---

## 3. Locator Syntax

The locator strategies are the same, but the separator character differs.

| Strategy | SeleniumLibrary | Browser library |
|---|---|---|
| ID | `id:user-name` | `id=user-name` |
| CSS | `css:[data-test="error"]` | `css=[data-test="error"]` |
| CSS (shorthand) | — | `[data-test="error"]` |
| Link text | `link:Sauce Labs Backpack` | `text=Sauce Labs Backpack` |
| XPath | `xpath=//button` | `xpath=//button` |

SeleniumLibrary uses a colon (`:`) to separate strategy from value. Browser library uses an equals sign (`=`), matching Playwright's native convention.

Both accept CSS selectors without a prefix when the selector is unambiguous (`[data-test="error"]` works in both).

---

## 4. Typing Into Fields

```robot
# SeleniumLibrary
Input Text    ${username_input}    ${username}

# Browser library
Fill Text    ${username_input}    ${username}
```

`Fill Text` clears the field before typing. `Input Text` appends if the field already has a value unless you clear it explicitly first. `Fill Text` is the safer default.

Browser library also has `Type Text` (appends, no clear) and `Press Keys` for special keys.

---

## 5. Clicking Elements

**SeleniumLibrary** has two keywords. You must choose the right one based on the HTML element type:

```robot
Click Button     ${login_button}    ← only for <button> elements
Click Element    ${cart_link}       ← for any other element
```

Using `Click Button` on a non-button element fails. Using `Click Element` on a button works but is less semantic.

**Browser library** has one keyword that works for everything:

```robot
Click    ${login_button}
Click    ${cart_link}
```

---

## 6. Assertions

SeleniumLibrary provides dedicated assertion keywords that only assert and return nothing.

```robot
# SeleniumLibrary
Location Should Be    ${inventory_url}
Title Should Be       ${site_title}
Page Should Contain   ${error_message}
```

Browser library uses **getter keywords with an inline assertion engine**. A getter can either return a value or assert it, depending on whether you pass an assertion operator:

```robot
# Browser library — assert only (no return value used)
Get Url      ==    ${inventory_url}
Get Title    ==    ${site_title}

# Browser library — assert AND capture the value
${current_url}=    Get Url    ==    ${inventory_url}
```

### Assertion operators

| Operator | Meaning |
|---|---|
| `==` | equals |
| `!=` | not equal |
| `*=` | contains |
| `^=` | starts with |
| `$=` | ends with |
| `matches` | regex match |
| `validate` | custom Python expression |

Example — checking the error message contains expected text:

```robot
# SeleniumLibrary
Page Should Contain    ${error_invalid_login}

# Browser library — asserts the specific error element contains the text
Get Text    ${error_locator}    *=    ${error_invalid_login}
```

The Browser library version is more precise: it checks the specific error container, not the entire page body.

---

## 7. Waiting

This is where Browser library saves the most time in practice.

**SeleniumLibrary** relies on explicit waits. If you forget one, the test becomes flaky:

```robot
Wait Until Element Is Visible    ${first_name_input}
Wait Until Element Is Enabled    ${first_name_input}
Input Text    ${first_name_input}    ${value}
```

**Browser library** builds waiting into every action. Before `Fill Text`, `Click`, `Get Text`, etc., Playwright automatically waits for the element to be:
- attached to the DOM
- visible
- stable (not animating)
- enabled (not disabled)
- not covered by another element

You only write the action. No explicit `Wait Until` calls needed in most cases.

```robot
# Browser library — the wait is implicit
Fill Text    ${first_name_input}    ${value}
```

When you do need an explicit wait, the keyword is `Wait For Elements State`:

```robot
Wait For Elements State    ${locator}    visible
Wait For Elements State    ${locator}    enabled
Wait For Elements State    ${locator}    hidden
```

---

## 8. Teardown

```robot
# SeleniumLibrary
Test Teardown    Close Browser    ← closes the one browser opened by Open Browser

# Browser library
Test Teardown    Close Browser    ← closes ALL open browsers, contexts, and pages
```

The keyword name is the same. The behavior is slightly different: Browser library's `Close Browser` is broader — it tears down everything the suite opened.

---

## 9. Full Side-by-Side: `Login With Credentials`

**SeleniumLibrary:**

```robot
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}
```

**Browser library:**

```robot
Login With Credentials
    [Arguments]    ${username}    ${password}
    Fill Text    ${username_input}    ${username}
    Fill Text    ${password_input}    ${password}
    Click        ${login_button}
```

---

## 10. Full Side-by-Side: `Login Template`

**SeleniumLibrary:**

```robot
Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Page Should Contain    ${expected}
    END
```

**Browser library:**

```robot
Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Get Text    ${error_locator}    *=    ${expected}
    END
```

---

## 11. Installation

SeleniumLibrary only needs the Python package and a matching ChromeDriver:

```bash
pip install robotframework-seleniumlibrary
```

Browser library requires the Python package **and** a one-time Node.js/Playwright browser download:

```bash
pip install robotframework-browser
rfbrowser init
```

`rfbrowser init` downloads Chromium, Firefox, and WebKit binaries managed by Playwright (~400 MB total). They are kept separate from any system Chrome installation.

---

## 12. When to Use Each

### Use Browser library when

- **Speed matters** — CI pipelines or large suites benefit from the ~2× faster execution
- **Reliability** — built-in auto-waiting eliminates an entire class of flaky tests caused by missing `Wait Until` calls
- **Multi-browser testing** — `New Browser    firefox` or `New Browser    webkit` requires no extra drivers
- **Parallel execution** — multiple `New Context` instances run in the same browser process without interference
- **Modern apps** — better support for shadow DOM, iframes, and complex SPAs

### Use SeleniumLibrary when

- **Existing large codebase** — migrating thousands of tests is a significant cost
- **Selenium Grid / WebDriver protocol** — required by your organisation's remote execution infrastructure
- **Chrome DevTools Protocol (CDP)** — advanced browser control via CDP is more established in SeleniumLibrary
- **Team familiarity** — the team already knows SeleniumLibrary and the gain does not justify retraining

### Summary

| Concern | SeleniumLibrary | Browser library |
|---|---|---|
| Speed | Baseline | ~2× faster |
| Auto-waiting | Manual `Wait Until` | Built-in |
| Browser support | Chrome, Firefox, Edge (needs driver) | Chromium, Firefox, WebKit (bundled) |
| Setup simplicity | Simple (`pip install`) | Requires `rfbrowser init` |
| Incognito/isolation | ChromeOptions boilerplate | `New Context` (built-in) |
| Assertion style | Separate assertion keywords | Inline operators on getters |
| Click keyword | `Click Button` / `Click Element` | `Click` (universal) |
| Existing ecosystem | Large, mature, widely documented | Newer, growing fast |

---

## Running the Comparison

```bash
# Selenium version
python -m robot -d results/selenium test_script/web/login.robot

# Browser library version
python -m robot -d results/browser test_script/web/login_browser.robot
```

Open `results/selenium/report.html` and `results/browser/report.html` to compare logs side by side.
