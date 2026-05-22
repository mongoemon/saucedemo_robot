*** Settings ***
Documentation    Login tests using the Browser library (Playwright) — mirrors login.robot for comparison.
Resource         ${CURDIR}/../../resource/web/login_page_browser.resource
Test Setup       Open Login Page
Test Teardown    Close Browser
Test Tags        login    browser

*** Test Cases ***
TC_Login_001 - Login with Valid Credentials
    [Tags]    smoke    positive
    [Template]    Login Template
    ${standard_user}    ${valid_password}    ${success}

TC_Login_002 - Login success with problem user
    [Tags]    positive
    [Template]    Login Template
    ${problem_user}    ${valid_password}    ${success}

TC_Login_003 - Login success with performance glitch user
    [Tags]    positive
    [Template]    Login Template
    ${performance_glitch_user}    ${valid_password}    ${success}

TC_Login_004 - Login unsuccess with invalid username
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${valid_password}    ${error_invalid_login}

TC_Login_005 - Login unsuccess with invalid password
    [Tags]    negative
    [Template]    Login Template
    ${standard_user}    ${invalid_password}    ${error_invalid_login}

TC_Login_006 - Login unsuccess with invalid username and password
    [Tags]    negative
    [Template]    Login Template
    ${invalid_username}    ${invalid_password}    ${error_invalid_login}

TC_Login_007 - Login unsuccess with empty username
    [Tags]    negative
    [Template]    Login Template
    ${EMPTY}    ${valid_password}    ${error_username_required}

TC_Login_008 - Login unsuccess with empty password
    [Tags]    negative
    [Template]    Login Template
    ${standard_user}    ${EMPTY}    ${error_password_required}

TC_Login_009 - Login unsuccess with empty username and password
    [Tags]    negative
    [Template]    Login Template
    ${EMPTY}    ${EMPTY}    ${error_username_required}

TC_Login_010 - Login with Locked Out User
    [Tags]    negative
    [Template]    Login Template
    ${locked_out_user}    ${valid_password}    ${error_locked_out_user}
