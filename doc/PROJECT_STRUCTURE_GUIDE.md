# SauceDemo Robot Framework — Project Structure Guide

This guide explains **why** the project is structured the way it is, using real files as annotated examples. It is aimed at anyone joining the project or learning Robot Framework best practices.

---

## 1. Directory Layout

```
saucedemo/
├── resource/
│   └── web/
│       ├── common.resource           ← shared browser setup + global variables
│       ├── login_page.resource       ← login page keywords + variables
│       ├── product_page.resource     ← product/inventory page keywords + variables
│       ├── cart_page.resource        ← cart page keywords + variables
│       └── checkout_page.resource    ← checkout flow keywords + variables (info + overview + complete)
├── test_script/
│   └── web/
│       ├── login.robot               ← 10 login tests
│       ├── product.robot             ← 13 product/sorting tests
│       ├── cart.robot                ← 6 cart tests
│       ├── checkout.robot            ← 11 checkout tests (info + overview merged)
│       └── E2E.robot                 ← 2 full end-to-end order flow tests
├── drivers/
│   └── chromedriver.exe
├── results/                          ← robot output (gitignored)
└── doc/
    └── PROJECT_STRUCTURE_GUIDE.md    ← you are here
```

**Rule of thumb**: one resource file per page; variables live inside the resource file that owns them. No separate `variable/` directory.

---

## 2. The Layered Architecture

```
Test Case (what to verify)
    └── Page Keyword (how to interact with one page)
            └── SeleniumLibrary Keyword (raw browser action)
```

Test cases never call raw Selenium keywords directly (`Click Element`, `Input Text`, etc.). They only call meaningful page-level keywords like `Login With Valid Credentials` or `Add Products To Cart`. This is the **Page Object Model** principle applied to Robot Framework.

---

## 3. Annotated Example — `resource/web/common.resource`

```robot
*** Settings ***
Library    SeleniumLibrary      ← imported once here; all page resources inherit it
Library    Collections          ← needed for Create List / Append To List

*** Variables ***
${browser}               Chrome
${base_url}              https://www.saucedemo.com/
${inventory_url}         https://www.saucedemo.com/inventory.html
...
${shopping_cart_badge}   css:[data-test="shopping-cart-badge"]   ← global element, lives here

*** Keywords ***
Open Login Page
    ...                         ← single place to change browser launch config

Get Texts From Elements
    [Arguments]    ${locator}   ← reusable utility: collect all visible texts into a list
    ...
```

**Why this is great:**
- `Open Login Page` is the test setup for every suite. Centralising it means one edit changes every suite's browser launch config simultaneously.
- `Get Texts From Elements` eliminates a FOR-loop copy-paste from every keyword that needs to collect element texts (used in sorting AND cart item retrieval).
- `${shopping_cart_badge}` is a global UI element visible on all pages; defining it here avoids it being duplicated in product, cart, and checkout files.

---

## 4. Annotated Example — `resource/web/login_page.resource`

```robot
*** Settings ***
Resource    ${CURDIR}/common.resource   ← gets SeleniumLibrary + global vars for free

*** Variables ***
${standard_user}    standard_user       ← test data lives next to the keywords that use it
${valid_password}   secret_sauce
${success}          success             ← sentinel value for the Login Template comparison

${error_invalid_login}   Epic sadface: ...   ← expected UI text stored as a named constant

*** Keywords ***
Login With Credentials          ← low-level: types into the form and clicks
Login With Valid Credentials    ← higher-level: calls the above + verifies success
Verify Login Success            ← assertion-only keyword, reusable by other suites
Login Template                  ← data-driven keyword used by every TC in login.robot
```

**Why this is great:**
- Variables and keywords for the login page are **co-located**. A developer maintaining login never has to open a separate variable file.
- `Login With Valid Credentials` wraps `Login With Credentials` and adds a verification step. Higher-level keywords compose lower-level ones — no duplication.
- `Login Template` is the single keyword behind all 10 login tests. The test cases only supply data rows; the verification logic is defined once.

---

## 5. Annotated Example — `resource/web/product_page.resource`

### Consolidated sorting (4 keywords → 2)

**Before:**
```robot
Verify Product Sorting A-Z
    Select From List By Value    ${sort_dropdown}    ${atoz}
    List Selection Should Be     ${sort_dropdown}    ${atoz}
    ${actual_list}=    Get WebElements    ${product_name_items}
    ${product_names}=    Create List
    FOR    ${element}    IN    @{actual_list}
        ${text}=    Get Text    ${element}
        Append To List    ${product_names}    ${text}
    END
    ${sorted_list}=    Evaluate    sorted($product_names)
    Should Be Equal    ${product_names}    ${sorted_list}

Verify Product Sorting Z-A
    ...  (identical body, only reversed=True differs)

Verify Product Sorting Low To High
    ...  (identical body, uses price_items and float key)

Verify Product Sorting High To Low
    ...  (identical body, reversed=True)
```

**After:**
```robot
Verify Product Name Sorting
    [Arguments]    ${sort_option}    ${reverse}
    Select From List By Value    ${sort_dropdown}    ${sort_option}
    List Selection Should Be     ${sort_dropdown}    ${sort_option}
    ${names}=    Get Texts From Elements    ${product_name_items}   ← reuses common helper
    ${sorted}=    Evaluate    sorted($names, reverse=$reverse)
    Should Be Equal    ${names}    ${sorted}

Verify Product Price Sorting
    [Arguments]    ${sort_option}    ${reverse}
    ...  same shape, uses price_items + float key
```

**Why this is great:**
- 4 nearly-identical keywords became 2 parameterised ones. Any bug in the sort logic only needs one fix.
- The `${reverse}` argument is a Robot Framework boolean (`${True}` / `${False}`), so the Python `Evaluate` expression receives it as a native Python value — no string conversion needed.
- `Get Texts From Elements` (from `common.resource`) eliminates the FOR loop inline, keeping each keyword at ≤ 10 lines.

### Paired FOR loop for remove

**Before:**
```robot
Remove Sauce Labs Products From Cart
    Click Button    id:${backpack_remove_button}
    Wait Until Element Is Visible    id:${backpack_add_to_cart_button}
    Click Button    id:${bike_light_remove_button}
    Wait Until Element Is Visible    id:${bike_light_add_to_cart_button}
    ...  (10 lines for 5 products)
```

**After:**
```robot
Remove Sauce Labs Products From Cart
    FOR    ${remove_id}    ${add_id}    IN
    ...    ${backpack_remove_button}       ${backpack_add_to_cart_button}
    ...    ${bike_light_remove_button}     ${bike_light_add_to_cart_button}
    ...    (3 more pairs)
        Click Button    id:${remove_id}
        Wait Until Element Is Visible    id:${add_id}
    END
```

**Why this is great:**
- Robot Framework's paired `FOR ${x} ${y} IN` loop unpacks two variables per iteration.
- Adding a sixth product means adding one line to the data, not two action lines.

---

## 6. Annotated Example — `test_script/web/checkout.robot`

This file is the result of **merging two separate test files** (`checkout_your_info.robot` + `checkout_overview.robot`) into one. Both tested different steps of the same checkout flow, shared the same imports, and needed the same helper keywords.

```robot
*** Settings ***
Documentation    Checkout flow tests: info form validation, overview display, ...
Test Tags        checkout           ← default tag applied to every test in this file

*** Test Cases ***
TC_Checkout_Info_001 - ...
    [Tags]    smoke    positive     ← additional tags on individual tests
    [Template]    Checkout Info Template
    ${first_name}    ...

TC_Checkout_Overview_004 - Verify finished checkout order
    [Tags]    smoke    positive
    Navigate To Checkout Overview    @{ALL_PRODUCTS}   ← expands list to individual args
    Click Finish Button
    Verify Checkout Complete Page Displays Correct Information

*** Keywords ***
Checkout Info Template         ← orchestration keyword: owns the full flow for info tests
Navigate To Checkout Overview  ← shared setup: login → add products → cart → info → overview
```

**Why this is great:**
- `Navigate To Checkout Overview` eliminates 6 repeated lines from three overview test cases. Each test case now expresses only what makes it unique — the assertion after reaching the overview page.
- `[Template]    Checkout Info Template` means the six info-form tests are pure data rows. When the form behaviour changes, only the template keyword needs updating.
- `Test Tags    checkout` in `*** Settings ***` applies the tag to every test, so `robot -i checkout` runs just this file. Individual tests then add `smoke` or `negative` tags for finer control.
- `@{ALL_PRODUCTS}` (defined in `product_page.resource`) is a named list of all six add-to-cart button IDs. When the product catalogue changes, updating one list fixes every test that uses it.

---

## 7. Tag Strategy

| Tag | Meaning | Usage |
|---|---|---|
| `smoke` | Critical happy-path test; must pass before any deployment | `robot -i smoke` |
| `positive` | Tests a valid / happy-path scenario | — |
| `negative` | Tests invalid input or error conditions | `robot -i negative` |
| `login` / `product` / `cart` / `checkout` / `e2e` | Feature area | `robot -i cart` |
| `sorting` | Product sorting sub-group | `robot -i sorting` |

Suite-level `Test Tags` sets the feature tag for all tests in the file, so developers only need to add `smoke` or `negative` on the individual test, keeping it DRY.

---

## 8. Running Tests

```bash
# Run all tests
python -m robot -d results test_script/web

# Run only smoke tests (quick sanity check)
python -m robot -d results -i smoke test_script/web

# Run a single feature area
python -m robot -d results -i cart test_script/web

# Run a single suite
python -m robot -d results test_script/web/checkout.robot

# Run a specific test by name
python -m robot -d results -t "TC_Login_001*" test_script/web/login.robot
```

After each run, open `results/report.html` in a browser for the full test report.
