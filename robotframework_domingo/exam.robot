*** Settings ***

Library    ../Libraries/common.py
Library    SeleniumLibrary
Library    Collections

Suite Setup       Suite Init
Suite Teardown    Close All Browsers

*** Variables ***

${app_url}         https://marmelab.com/react-admin-demo/#/login
${created_msg}     //div[text()="Customer created"]
${updated_msg}     //div[contains(text(),"updated")]
@{USERS}
@{FAILED_USERS}

*** Test Cases ***

TASK-01 Add First 5 Users
    @{first_five}    Get Slice From List    ${USERS}    0    5
    FOR    ${user}    IN    @{first_five}
        Navigate to Customers Page
        Open Create Customer Modal
        Input User Details    ${user}[first_name]    ${user}[last_name]    ${user}[email]
        Submit Create Customer Modal
    END

TASK-02 Update Existing Customers
    @{last_five}    Get Slice From List    ${USERS}    5    10
    FOR    ${row}    ${user}    IN ENUMERATE    @{last_five}    start=6
        Navigate to Customers Page
        Open Customer Row By Index    ${row}
        Update Customer Details    ${user}[first_name]    ${user}[last_name]    ${user}[email]
    END

TASK-03 Verify Table Data
    ${num}    Set Variable    ${0}
    FOR    ${user}    IN    @{USERS}
        ${num}    Evaluate    ${num} + 1
        Verify Customer Record    ${num}    ${user}
    END
    Should Be Empty    ${FAILED_USERS}    Mismatch found for: ${FAILED_USERS}

TASK-04 Count Users With Orders
    Navigate to Customers Page
    ${count}    Set Variable    ${0}
    ${total}    Get Length    ${USERS}
    FOR    ${user}    IN    @{USERS}
        ${full_name}    Set Variable    ${user}[first_name] ${user}[last_name]
        Search For Customer    ${full_name}
        ${orders_text}    Get Text    //tbody//tr[contains(normalize-space(.),"${full_name}")]/td[4]
        ${orders}    Evaluate    int($orders_text.strip() or 0)
        IF    ${orders} > 0
            ${count}    Evaluate    ${count} + 1
            Log To Console    ${count}. ${full_name} - ${orders} orders
        END
    END
    ${summary}    Set Variable    Users with orders: ${count} out of ${total}
    ${line}    Evaluate    "=" * len($summary)
    Log To Console    \n${line}
    Log To Console    ${summary}
    log To Console    ${line}
*** Keywords ***

Suite Init
    ${users}    Get Users
    Set Suite Variable    ${USERS}    ${users}
    Open Browser    ${app_url}    chrome    options=add_argument("--start-maximized")
    Login User

Login User
    [Arguments]    ${username}=demo    ${password}=demo

    Wait Until Element Is Visible    //input[@name="username"]
    Input Text    //input[@name="username"]    ${username}
    Wait Until Element Is Visible    //input[@name="password"]
    Input Text    //input[@name="password"]    ${password}
    Click Button    //button[@type="submit"]

    Wait Until Element Is Visible    //p[text()="Dashboard"]
    Wait Until Element Is Visible    //*[contains(@class,"MuiSkeleton")]

Navigate to Customers Page
    Click Element    //a[p[text()="Customers"]]
    Wait Until Element Is Visible    //h6[descendant::span[text()="Customers"]]
    Wait Until Element Is Visible    //table
    Wait Until Element Is Visible    //tbody//tr
    ${search_visible}    Run Keyword And Return Status    Element Should Be Visible    //input[@placeholder="Search"]
    IF    ${search_visible}
        Clear Then Input Text    //input[@placeholder="Search"]    ${EMPTY}
    END

Open Create Customer Modal
    Click Element    //a[@aria-label="Create"]
    Wait Until Element Is Visible    //input[@name="first_name"]    15s

Input User Details
    [Arguments]    ${first_name}    ${last_name}    ${email}
    Input Text    //input[@name="first_name"]    ${first_name}
    Input Text    //input[@name="last_name"]    ${last_name}
    Input Text    //input[@name="email"]    ${email}

Submit Create Customer Modal
    Click Button    //button[@aria-label="Save"]
    Wait Until Element Is Visible    ${created_msg}
    Wait Until Element Is Not Visible    ${created_msg}    15s

Open Customer Row By Index
    [Arguments]    ${row}
    Click Element    (//tbody//tr)[${row}]//td[2]
    Wait Until Element Is Visible    //input[@name="first_name"]

Open Customer Row By Name
    [Arguments]    ${full_name}
    Search For Customer    ${full_name}
    Click Element    //tbody//tr[contains(normalize-space(.),"${full_name}")]//td[2]
    Wait Until Element Is Visible    //input[@name="first_name"]

Search For Customer
    [Arguments]    ${full_name}
    Wait Until Element Is Visible    //input[@placeholder="Search"]
    Clear Then Input Text    //input[@placeholder="Search"]    ${full_name}
    Wait Until Element Is Visible    //tbody//tr[contains(normalize-space(.),"${full_name}")]    15s

Update Customer Details
    [Arguments]    ${first_name}    ${last_name}    ${email}
    Clear Then Input Text    //input[@name="first_name"]    ${first_name}
    Clear Then Input Text    //input[@name="last_name"]    ${last_name}
    Clear Then Input Text    //input[@name="email"]    ${email}
    Click Button    //button[@aria-label="Save"]
    Wait Until Element Is Visible    ${updated_msg}
    Wait Until Element Is Not Visible    ${updated_msg}    15s

Verify Customer Record
    [Arguments]    ${num}    ${user}
    ${full_name}    Set Variable    ${user}[first_name] ${user}[last_name]
    Navigate to Customers Page
    Open Customer Row By Name    ${full_name}

    ${first_ok}    Check Field    //input[@name="first_name"]    ${user}[first_name]
    ${last_ok}     Check Field    //input[@name="last_name"]     ${user}[last_name]
    ${email_ok}    Check Field    //input[@name="email"]         ${user}[email]
    ${name_ok}     Evaluate    $first_ok and $last_ok

    ${name_res}     Set Variable If    ${name_ok}     OK    FAIL
    ${email_res}    Set Variable If    ${email_ok}    OK    FAIL

    Log To Console    \n====== User ${num} ======
    Log To Console    Name: ${name_res}
    Log To Console    Email: ${email_res}

    IF    not ${name_ok} or not ${email_ok}
        Append To List    ${FAILED_USERS}    ${full_name}
    END

Check Field
    [Arguments]    ${locator}    ${expected}
    ${ok}    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    6x    500ms
    ...    Textfield Value Should Be    ${locator}    ${expected}
    RETURN    ${ok}

Clear Then Input Text
    [Arguments]    ${locator}    ${text}
    Press Keys    ${locator}    CTRL+a    BACKSPACE
    Input Text    ${locator}    ${text}
