# Robot Framework Setup for SauceDemo

This project tests the SauceDemo web application using Robot Framework, SeleniumLibrary, and a Page Object Model structure.

## Prerequisites

- Python 3.12 or higher
- Chrome browser
- ChromeDriver `148.0.7778.167` is included at `drivers/chromedriver.exe`

## Installation

```bash
pip install -r requirements.txt
```

## Project Structure

```text
saucedemo/
  resource/
    web/
      common.resource             ← shared browser setup, global variables, utility keywords
      login_page.resource         ← login page keywords + locators + test data
      product_page.resource       ← inventory page keywords + locators + sort options
      cart_page.resource          ← cart page keywords + item data + locators
      checkout_page.resource      ← full checkout flow keywords + form locators + expected values
    api/
      http_api.resource           ← HTTP session, status, header, timing keywords
      storage_api.resource        ← localStorage read / write / assert keywords
  test_script/
    web/
      login.robot                 ← 10 login tests (data-driven template)
      product.robot               ← 13 product and sorting tests
      cart.robot                  ← 6 cart tests
      checkout.robot              ← 11 checkout tests (info form + overview merged)
      E2E.robot                   ← 2 full end-to-end order flow tests
    api/
      http_api.robot              ← 15 HTTP-level tests (no browser required)
      storage_api.robot           ← 9 browser localStorage API tests
  drivers/
    chromedriver.exe
  results/                        ← robot output (gitignored)
  doc/
    PROJECT_STRUCTURE_GUIDE.md
    API_TESTING_GUIDE.md
```

Each page has **one resource file** that owns everything for that page: locators, variables, and keywords. There is no separate `keyword/` or `variable/` subdirectory.

## How To Read The Test Structure

Start from a test script, for example:

```text
test_script/web/login.robot
```

The test cases supply data rows and delegate to a named template keyword:

```robot
TC_Login_004 - Verify login with invalid username
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${valid_password}    ${error_invalid_login}
```

Read that as:

```text
username        = ${invalid_username}   → "invalid"
password        = ${valid_password}     → "secret_sauce"
expected result = ${error_invalid_login}
```

The test case does not call any Selenium actions. All interaction logic lives in `Login Template` inside `login_page.resource`.

For a full explanation of Robot Framework file sections, keywords, locators, templates, and POM conventions, see [ROBOT_FRAMEWORK_GUIDE.md](doc/ROBOT_FRAMEWORK_GUIDE.md).

For a focused guide on what makes a Page Object Model solid and maintainable, see [SOLID_POM_GUIDE.md](doc/SOLID_POM_GUIDE.md).

For practical examples of finding and comparing Selenium locators from HTML, see [ROBOT_LOCATOR_GUIDE.md](doc/ROBOT_LOCATOR_GUIDE.md).

For an annotated walk-through of the actual project files and the decisions behind them, see [PROJECT_STRUCTURE_GUIDE.md](doc/PROJECT_STRUCTURE_GUIDE.md).

For a side-by-side comparison of SeleniumLibrary and the Browser library (Playwright) with benchmark results, see [BROWSER_LIBRARY_GUIDE.md](doc/BROWSER_LIBRARY_GUIDE.md).

For a beginner step-by-step walkthrough of how a test suite works end to end, see [BEGINNER_WALKTHROUGH.md](doc/BEGINNER_WALKTHROUGH.md).

For the API test layer (HTTP status/header/performance tests and browser localStorage API tests), see [API_TESTING_GUIDE.md](doc/API_TESTING_GUIDE.md).

## Test Flow

### Login flow

```text
Login Template
    Login With Credentials    ← types username/password and clicks Login
    IF success:
        Verify Login Success  ← asserts URL and page title
    ELSE:
        Page Should Contain   ← asserts the error message is visible
```

`login.robot` imports the resource file with:

```robot
Resource    ${CURDIR}/../../resource/web/login_page.resource
```

`login_page.resource` imports `common.resource`, which brings in SeleniumLibrary and the global browser config:

```robot
Resource    ${CURDIR}/common.resource
```

### End-to-end flow

```text
Login With Valid Credentials
Add Products To Cart          ← clicks buttons, waits for each to flip to Remove
Click On Shopping Cart Icon   ← navigates to cart
Get Cart Item Details         ← collects names, descriptions, prices, count
Click Checkout Button
Submit User Information       ← fills and submits the info form
Verify Checkout Overview Page Is Opened
Click Finish Button
Verify Checkout Complete Page Displays Correct Information
Click Logout Button
```

## Resource Path Rules

Robot Framework resource paths are relative to the importing file.

From a test file:

```text
test_script/web/login.robot  →  resource/web/login_page.resource
```

```robot
Resource    ${CURDIR}/../../resource/web/login_page.resource
```

From a page resource file:

```text
resource/web/login_page.resource  →  resource/web/common.resource
```

```robot
Resource    ${CURDIR}/common.resource
```

## Running Tests

```bash
# Run all tests (UI + API)
python -m robot -d results test_script/

# Run only smoke tests across all layers
python -m robot -d results -i smoke test_script/

# Run UI tests only
python -m robot -d results test_script/web/

# Run API tests only (HTTP + storage)
python -m robot -d results/api test_script/api/

# Run HTTP API tests only — no browser, fastest feedback
python -m robot -d results/api test_script/api/http_api.robot

# Run a single feature area
python -m robot -d results -i cart test_script/web/

# Run a single suite
python -m robot -d results test_script/web/checkout.robot

# Run a specific test by name
python -m robot -d results -t "TC_Login_001*" test_script/web/login.robot
```

## Output

After running tests, open:

- `results/report.html` — test execution report
- `results/log.html` — detailed test log with screenshots on failure
- `results/output.xml` — raw Robot Framework result data
