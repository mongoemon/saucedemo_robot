# Beginner Walkthrough — How a Robot Framework Test Works

This guide walks through one complete Robot Framework test suite from top to bottom.
No prior Robot Framework experience is assumed.

**File we will read:** `test_script/web/login.robot`

By the end of this guide you will understand:
- what every line in that file does
- where variables and keywords come from
- how the test cases actually run
- how the browser opens, acts, and closes

---

## Step 1 — Read the file from the top

Open `test_script/web/login.robot`:

```robot
*** Settings ***
Documentation    Login functionality tests for the SauceDemo web application.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        login

*** Test Cases ***
TC_Login_001 - Login with Valid Credentials
    [Tags]    smoke    positive
    [Template]    Login Template
    ${standard_user}    ${valid_password}    ${success}

TC_Login_004 - Login unsuccess with invalid username
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${valid_password}    ${error_invalid_login}

... (8 more test cases with the same shape)
```

A Robot Framework file is divided into sections marked with `*** Section Name ***`.
This file has two sections: `*** Settings ***` and `*** Test Cases ***`.

---

## Step 2 — Understand the Settings section

```robot
*** Settings ***
Documentation    Login functionality tests for the SauceDemo web application.
Resource         ${CURDIR}/../../resource/web/login_page.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        login
```

Each line in `*** Settings ***` is a **setting** that applies to the entire file.

### `Documentation`

A human-readable description of what this test file covers.
It shows up in the HTML report. It does not affect execution.

### `Resource`

```robot
Resource    ${CURDIR}/../../resource/web/login_page.resource
```

This imports another file. Think of it like `import` in Python or `#include` in C.

After this line, every **variable** and every **keyword** defined in `login_page.resource`
becomes available to use in this file.

`${CURDIR}` is a built-in Robot Framework variable that expands to the directory of the
current file. From `test_script/web/`, going `../../` navigates up to the project root,
then down into `resource/web/`.

```
test_script/web/login.robot
       ↑ two levels up = project root
resource/web/login_page.resource
```

### `Test Setup`

```robot
Test Setup    Open Login Page
```

Before **every** test case in this file, Robot Framework calls `Open Login Page`.
This is where the browser launches and navigates to the site.

You write it once here and it applies to all 10 tests automatically.

### `Test Teardown`

```robot
Test Teardown    Close Browser
```

After **every** test case — whether it passes or fails — Robot Framework calls `Close Browser`.

This is important. If a test fails in the middle, the teardown still runs.
Without it, a failed test would leave a browser open on the screen.

### `Test Tags`

```robot
Test Tags    login
```

Every test in this file automatically gets the tag `login`.
You can then run only the login tests from the command line:

```bash
python -m robot -i login test_script/web
```

Individual test cases can add more tags on top of this with `[Tags]`.

---

## Step 3 — Read one test case

```robot
TC_Login_001 - Login with Valid Credentials
    [Tags]    smoke    positive
    [Template]    Login Template
    ${standard_user}    ${valid_password}    ${success}
```

### The test case name

`TC_Login_001 - Login with Valid Credentials` is just a name.
The name shows up in the HTML report and in the terminal output.
The `TC_Login_001` prefix is a naming convention: `TC` = Test Case, `001` = sequence number.

### `[Tags]    smoke    positive`

This test gets two extra tags on top of the suite-level `login` tag.
So this test has three tags in total: `login`, `smoke`, `positive`.

- `smoke` means this test covers a critical path that must pass before anything else.
- `positive` means this test uses valid, expected inputs.

### `[Template]    Login Template`

This is the key to understanding the whole file.

`[Template]` means: **do not read the lines below as steps — read them as data**.

Instead of calling keywords one by one, the test case says:
> "Run the keyword `Login Template`, and pass the lines below as arguments."

So `${standard_user}    ${valid_password}    ${success}` are the **three arguments**
passed to `Login Template`.

This pattern is called a **data-driven test**. The logic is defined once in the
template keyword. The test cases only supply different data rows.

### Where do `${standard_user}`, `${valid_password}`, and `${success}` come from?

They are variables. Variables in Robot Framework start with `${}`.
They are defined in the imported resource file `login_page.resource`.
We will trace them in Step 5.

---

## Step 4 — Look at a negative test case

```robot
TC_Login_004 - Login unsuccess with invalid username
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${valid_password}    ${error_invalid_login}
```

This test has the same structure as TC_Login_001.
It uses the same template keyword: `Login Template`.
The only difference is the data row:

- argument 1: `${invalid_username}` → the value `"invalid"`
- argument 2: `${valid_password}` → the value `"secret_sauce"`
- argument 3: `${error_invalid_login}` → the expected error message text

Because both TC_Login_001 and TC_Login_004 use the same `Login Template`, the test
logic is written only once. Adding a new login scenario means adding one data row,
not rewriting any keyword.

---

## Step 5 — Follow the chain into the resource file

The test file imports `resource/web/login_page.resource`.
Open that file to find where variables and keywords come from.

```robot
*** Settings ***
Resource    ${CURDIR}/common.resource

*** Variables ***
${username_input}           id:user-name
${password_input}           id:password
${login_button}             id:login-button

${standard_user}            standard_user
${locked_out_user}          locked_out_user
${problem_user}             problem_user
${performance_glitch_user}  performance_glitch_user
${invalid_username}         invalid
${valid_password}           secret_sauce
${invalid_password}         invalid

${success}                  success
${error_invalid_login}      Epic sadface: Username and password do not match any user in this service
${error_username_required}  Epic sadface: Username is required
${error_password_required}  Epic sadface: Password is required
${error_locked_out_user}    Epic sadface: Sorry, this user has been locked out.
```

### The `*** Variables ***` section

This is where all the variables used in the test cases are defined.

```robot
${standard_user}    standard_user
```

This means: the variable `${standard_user}` holds the string value `standard_user`.

```robot
${error_invalid_login}    Epic sadface: Username and password do not match any user in this service
```

This is the exact error message the site shows when login fails. Storing it as a
named variable means:
- if the message ever changes, you fix it in one place
- the test case stays readable — `${error_invalid_login}` is clearer than a long string inline

```robot
${username_input}    id:user-name
```

This is a **locator** — it tells SeleniumLibrary which HTML element to interact with.
`id:user-name` means: find the element whose `id` attribute is `user-name`.

Locators are variables too. Storing them here means the test cases never need to
know anything about the HTML structure of the page.

### The chain goes one level deeper

`login_page.resource` also imports `common.resource`:

```robot
Resource    ${CURDIR}/common.resource
```

`common.resource` provides the variables `${inventory_url}` and `${site_title}`,
and the keyword `Open Login Page`. This is why the test file can use `Open Login Page`
in `Test Setup` even though that keyword is not defined in `login_page.resource` or
in `login.robot` itself.

The full import chain is:

```
login.robot
    └── login_page.resource
            └── common.resource
                    ├── SeleniumLibrary  ← the browser automation library
                    ├── ${inventory_url}
                    ├── ${site_title}
                    └── Open Login Page (keyword)
```

Everything flows upward. A test case in `login.robot` can use anything from any
level of this chain.

---

## Step 6 — Read the keywords in the resource file

```robot
*** Keywords ***
Login With Credentials
    [Arguments]    ${username}    ${password}
    Input Text     ${username_input}    ${username}
    Input Text     ${password_input}    ${password}
    Click Button   ${login_button}
```

A keyword is a named, reusable block of steps. It works like a function.

### `[Arguments]    ${username}    ${password}`

This declares that `Login With Credentials` accepts two inputs.
When another keyword calls it, it must provide two values:

```robot
Login With Credentials    standard_user    secret_sauce
```

Inside the keyword, `${username}` = `standard_user` and `${password}` = `secret_sauce`.

### The three steps inside

```robot
Input Text    ${username_input}    ${username}
```

`Input Text` is a keyword from **SeleniumLibrary** — the library that controls the browser.
It finds the element at the locator `${username_input}` (which resolves to `id:user-name`)
and types the value of `${username}` into it.

```robot
Input Text    ${password_input}    ${password}
Click Button  ${login_button}
```

Same pattern: find the password field and type, then find the login button and click it.

These three lines represent the browser actions a human would take: type username,
type password, click Login.

---

## Step 7 — Read `Login With Valid Credentials`

```robot
Login With Valid Credentials
    Login With Credentials    ${standard_user}    ${valid_password}
    Verify Login Success
```

This keyword composes two lower-level keywords.

1. It calls `Login With Credentials` with the standard user's credentials.
2. It then calls `Verify Login Success` to confirm the page changed correctly.

This is the **layered keyword** pattern. Higher-level keywords describe the intent
(`Login With Valid Credentials`). Lower-level keywords describe the mechanics
(`Input Text`, `Click Button`).

---

## Step 8 — Read `Verify Login Success`

```robot
Verify Login Success
    Location Should Be    ${inventory_url}
    Title Should Be       ${site_title}
```

These two lines are **assertions**. They check that something is true.

```robot
Location Should Be    ${inventory_url}
```

`Location Should Be` is a SeleniumLibrary keyword. It reads the current URL in the
browser and compares it to `${inventory_url}`.
If the URLs match, the step passes.
If they do not match, the test fails immediately and records the failure.

```robot
Title Should Be    ${site_title}
```

Same idea: checks that the `<title>` of the HTML page equals `Swag Labs`.

---

## Step 9 — Read `Login Template` — the keyword that runs every test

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

This keyword receives three arguments:
- `${username}` — who to log in as
- `${password}` — their password
- `${expected}` — what should happen: either `'success'` or an error message string

### The `IF / ELSE / END` block

```robot
IF    '${expected}' == 'success'
    Verify Login Success
ELSE
    Page Should Contain    ${expected}
END
```

This is a conditional. Robot Framework evaluates `'${expected}' == 'success'`:
- If it is true, call `Verify Login Success` (the happy path)
- If it is false, `${expected}` must be an error message — call `Page Should Contain`
  to confirm that message appears somewhere on the page

### Tracing TC_Login_001 through the whole chain

```
TC_Login_001 data row:
    ${standard_user}    ${valid_password}    ${success}
    = "standard_user"   "secret_sauce"       "success"

→ Login Template("standard_user", "secret_sauce", "success")
    → Login With Credentials("standard_user", "secret_sauce")
        → Input Text(id:user-name, "standard_user")      ← browser types username
        → Input Text(id:password, "secret_sauce")         ← browser types password
        → Click Button(id:login-button)                   ← browser clicks Login
    → IF "success" == "success"  → TRUE
        → Verify Login Success
            → Location Should Be("https://...inventory.html")   ← assert URL
            → Title Should Be("Swag Labs")                       ← assert title
```

### Tracing TC_Login_004 through the whole chain

```
TC_Login_004 data row:
    ${invalid_username}    ${valid_password}    ${error_invalid_login}
    = "invalid"            "secret_sauce"       "Epic sadface: ..."

→ Login Template("invalid", "secret_sauce", "Epic sadface: ...")
    → Login With Credentials("invalid", "secret_sauce")
        → Input Text(id:user-name, "invalid")
        → Input Text(id:password, "secret_sauce")
        → Click Button(id:login-button)
    → IF "Epic sadface: ..." == "success"  → FALSE
        → Page Should Contain("Epic sadface: ...")   ← assert error is visible
```

---

## Step 10 — Understand the execution order

Put it all together. When you run:

```bash
python -m robot -d results test_script/web/login.robot
```

Robot Framework repeats this cycle 10 times — once for each test case:

```
1. Test Setup fires
       → Open Login Page
             → launch Chrome incognito
             → navigate to https://www.saucedemo.com/
             → maximise the window

2. Test Case runs
       → Login Template(username, password, expected)
             → type username
             → type password
             → click Login
             → assert success URL  OR  assert error message

3. Test Teardown fires
       → Close Browser
             → close the Chrome window
```

Each test starts with a fresh browser. Nothing carries over from one test to the next.

---

## Step 11 — Read the terminal output

When you run the suite you see:

```
==============================================================================
Login :: Login functionality tests for the SauceDemo web application.
==============================================================================
TC_Login_001 - Login with Valid Credentials                           | PASS |
TC_Login_002 - Login success with problem user                        | PASS |
TC_Login_003 - Login success with performance glitch user             | PASS |
TC_Login_004 - Login unsuccess with invalid username                  | PASS |
TC_Login_005 - Login unsuccess with invalid password                  | PASS |
TC_Login_006 - Login unsuccess with invalid username and password     | PASS |
TC_Login_007 - Login unsuccess with empty username                    | PASS |
TC_Login_008 - Login unsuccess with empty password                    | PASS |
TC_Login_009 - Login unsuccess with empty username and password       | PASS |
TC_Login_010 - Login with Locked Out User                             | PASS |
------------------------------------------------------------------------------
Login :: Login functionality tests for the SauceDemo web application. | PASS |
10 tests, 10 passed, 0 failed
```

Each `| PASS |` means the test ran without any assertion failing.

When a test fails you would see `| FAIL |` followed by the error message, for example:

```
TC_Login_001 - Login with Valid Credentials                           | FAIL |
Location of current page should have been
'https://www.saucedemo.com/inventory.html'
but it was 'https://www.saucedemo.com/'.
```

---

## Step 12 — Read the HTML report

After each run, open `results/report.html` in a browser.

The report shows:
- which tests passed and failed
- how long each test took
- which tags were present
- a link to the detailed log for each test

Open `results/log.html` for the detailed log. It shows every keyword that ran,
every locator that was used, and screenshots of the page when a test failed.
This is the most useful tool for debugging a failing test.

---

## Summary — the three layers

Every Robot Framework test has three layers. They separate **what to test**,
**how to interact with the page**, and **what HTML elements to use**.

```
Layer 1 — Test Case (login.robot)
   What scenario to run, what data to use.
   No Selenium keywords. No locators. Just data rows.

       ↓ calls

Layer 2 — Page Keywords (login_page.resource)
   How to interact with the login page.
   Login Template → Login With Credentials → Input Text, Click Button.

       ↓ uses

Layer 3 — Variables (*** Variables *** in login_page.resource)
   Which HTML element, which URL, which expected message.
   id:user-name, https://...inventory.html, "Epic sadface: ..."
```

When the site changes:
- HTML element ID changes → fix the locator variable in Layer 3 only
- Login flow changes → fix the keyword in Layer 2 only
- New test scenario → add a data row in Layer 1 only

No layer needs to know the details of the other layers.
That separation is what makes the suite maintainable as it grows.
