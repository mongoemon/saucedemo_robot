*** Settings ***
Library    Browser

*** Variables ***
# URLs
${base_url}          https://www.saucedemo.com/
${inventory_url}     https://www.saucedemo.com/inventory.html
${site_title}        Swag Labs

# Locators  — Playwright uses = not : as the strategy separator
${username_input}    id=user-name
${password_input}    id=password
${login_button}      id=login-button
${error_locator}     css=[data-test="error"]

# Credentials
${standard_user}            standard_user
${locked_out_user}          locked_out_user
${problem_user}             problem_user
${performance_glitch_user}  performance_glitch_user
${invalid_username}         invalid
${valid_password}           secret_sauce
${invalid_password}         invalid

# Expected values
${success}                  success
${error_invalid_login}      Epic sadface: Username and password do not match any user in this service
${error_username_required}  Epic sadface: Username is required
${error_password_required}  Epic sadface: Password is required
${error_locked_out_user}    Epic sadface: Sorry, this user has been locked out.

*** Keywords ***
Open Login Page
    # New Context creates an isolated session (no shared cookies/storage) automatically.
    # No ChromeOptions boilerplate needed to suppress password popups.
    New Browser    chromium    headless=False
    New Context
    New Page       ${base_url}

Login With Credentials
    [Arguments]    ${username}    ${password}
    Fill Text    ${username_input}    ${username}
    Fill Text    ${password_input}    ${password}
    Click        ${login_button}

Login With Valid Credentials
    Login With Credentials    ${standard_user}    ${valid_password}
    Verify Login Success

Verify Login Success
    # Inline assertion: Get Url returns the value AND asserts it equals the expected URL.
    Get Url      ==    ${inventory_url}
    Get Title    ==    ${site_title}

Login Template
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Get Text    ${error_locator}    *=    ${expected}
    END
