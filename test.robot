*** Settings ***

Library    Libraries/common.py
Library    SeleniumLibrary

Suite Setup    Suite Init

*** Variables ***

${app_url}    https://marmelab.com/react-admin-demo/#/login

*** Test Cases ***

TEST-01
    Navigate to Customers Page
    Open Create Customer Modal
    Input User Details
    Submit Create Customer Modal
    Verify User Details
    Verify User Row Is Visible

*** Keywords ***

Suite Init
    Get Users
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
    Wait Until Element Is Visible    //img[contains(@src,"undefined")]    

Open Create Customer Modal
    Click Element    //a[@aria-label="Create"]
    Wait Until Element Is Visible    //div[contains(@class,"create-page")]
    Wait Until Element Is Visible    //input[@name="first_name"]

Input User Details
    Input Text    //input[@name="first_name"]    text
    Input Text    //input[@name="last_name"]    text
    Input Text    //input[@name="email"]    text@asd.com

Submit Create Customer Modal
    Click Button    //button[@aria-label="Save"]
    Wait Until Element Is Visible    //div[text()="Customer created"]

Verify User Details
    ${first_name}    Get Value    //input[@name="first_name"]
    ${last_name}    Get Value    //input[@name="last_name"]
    ${email}    Get Value    //input[@name="email"]

    Should Be Equal As Strings    ${first_name}    text
    Should Be Equal As Strings    ${last_name}    text
    Should Be Equal As Strings    ${email}    text@asd.com

Verify User Row Is Visible
    ${user_row}    Get Customer Row 
    Run Keyword If    not $user_row
    ...    Fail    Row Not Found

Get Customer Row 
    Navigate to Customers Page
    ${web_elems}    Get Webelements    //tbody//tr
    FOR    ${i}    ${elem}    IN ENUMERATE    @{web_elems}
        ${name}    Get Text    ((//tbody//tr)[${i+1}]//td)[2]
        ${name}    Clean Text    ${name}
        Return From Keyword If    "text text"=="${name}"    ${elem}
    END

    RETURN    None

Clean Text
    [Arguments]    ${text}
    ${text}    Evaluate    " ".join($text.strip().split())
    Return From Keyword    ${text}
    
Clear Then Input Text
    [Arguments]    ${locator}    ${text}
    Press Keys    ${locator}    CTRL+a    BACKSPACE
    Input Text    ${locator}    ${text}

    

