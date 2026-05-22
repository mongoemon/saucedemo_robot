*** Settings ***
Resource    ${CURDIR}/common.resource

*** Variables ***
# Locators
${username_input}           id:user-name
${password_input}           id:password
${login_button}             id:login-button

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
Login With Credentials
    [Documentation]    Enter username and password and submit the login form.
    [Arguments]    ${username}    ${password}
    Input Text    ${username_input}    ${username}
    Input Text    ${password_input}    ${password}
    Click Button    ${login_button}

Login With Valid Credentials
    [Documentation]    Log in as the standard user and assert the inventory page loads.
    Login With Credentials    ${standard_user}    ${valid_password}
    Verify Login Success

Verify Login Success
    [Documentation]    Assert the browser is on the inventory page after a successful login.
    Location Should Be    ${inventory_url}
    Title Should Be    ${site_title}

Login Template
    [Documentation]    Reusable login template: passes on success, asserts error message otherwise.
    [Arguments]    ${username}    ${password}    ${expected}
    Login With Credentials    ${username}    ${password}
    IF    '${expected}' == 'success'
        Verify Login Success
    ELSE
        Page Should Contain    ${expected}
    END
