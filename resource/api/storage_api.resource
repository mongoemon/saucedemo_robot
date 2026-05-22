*** Settings ***
Resource    ${CURDIR}/../web/common.resource

*** Variables ***
${cart_storage_key}        cart-contents
${session_username_key}    session-username

*** Keywords ***
Get LocalStorage Item
    [Documentation]    Return the raw string stored at the given localStorage key, or None if absent.
    [Arguments]    ${key}
    ${value}=    Execute JavaScript    return localStorage.getItem('${key}')
    RETURN    ${value}

Set LocalStorage Item
    [Documentation]    Write a raw string value to the given localStorage key.
    [Arguments]    ${key}    ${value}
    Execute JavaScript    localStorage.setItem('${key}', '${value}')

Remove LocalStorage Item
    [Documentation]    Delete the given key from localStorage.
    [Arguments]    ${key}
    Execute JavaScript    localStorage.removeItem('${key}')

Clear All LocalStorage
    [Documentation]    Wipe all localStorage data for the current origin.
    Execute JavaScript    localStorage.clear()

Get Cart From LocalStorage
    [Documentation]    Parse and return the cart contents as a Python list; returns an empty list when the key is absent.
    ${raw}=    Get LocalStorage Item    ${cart_storage_key}
    IF    $raw is None
        ${cart}=    Create List
        RETURN    ${cart}
    END
    ${cart}=    Evaluate    json.loads($raw)    json
    RETURN    ${cart}

Verify Cart Item Count In LocalStorage
    [Documentation]    Assert the number of items stored in the localStorage cart equals the expected count.
    [Arguments]    ${expected_count}
    ${cart}=    Get Cart From LocalStorage
    Length Should Be    ${cart}    ${expected_count}

Verify Cart Is Empty In LocalStorage
    [Documentation]    Assert the localStorage cart is absent or contains zero items.
    ${raw}=    Get LocalStorage Item    ${cart_storage_key}
    IF    $raw is not None
        ${cart}=    Evaluate    json.loads($raw)    json
        Length Should Be    ${cart}    0
    END

Get Session Username From LocalStorage
    [Documentation]    Return the value stored under the session-username localStorage key.
    ${username}=    Get LocalStorage Item    ${session_username_key}
    RETURN    ${username}

Verify Session Username In LocalStorage
    [Documentation]    Assert the localStorage session username matches the expected value.
    [Arguments]    ${expected_username}
    ${actual}=    Get Session Username From LocalStorage
    Should Be Equal    ${actual}    ${expected_username}

Verify Session Is Cleared In LocalStorage
    [Documentation]    Assert the session-username key is absent from localStorage after logout.
    ${username}=    Get Session Username From LocalStorage
    Should Be Equal    ${username}    ${None}

Inject Cart Items Via LocalStorage
    [Documentation]    Write a JSON integer array directly into the cart localStorage key and reload to sync the UI.
    [Arguments]    ${json_array}
    Set LocalStorage Item    ${cart_storage_key}    ${json_array}
    Reload Page
