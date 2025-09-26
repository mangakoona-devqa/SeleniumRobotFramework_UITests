*** Settings ***
Documentation     This Robot Framework test automates the end‑to‑end booking flow on the H&M website.  \
...               It opens the site, navigates to a clothing category, selects a random product, adds it to the bag,  \
...               proceeds to checkout, fills guest details, and validates that an order summary page appears. \
...               It also calls sample API endpoints and validates their JSON responses against local schemas.
Library           SeleniumLibrary
Library           RequestsLibrary
Library           JSONLibrary
Library           OperatingSystem
Suite Setup       Setup Browser
Suite Teardown    Close Browser

*** Variables ***
${BASE_URL}       https://www2.hm.com/en_in/index.html
${BROWSER}        chrome
${EMAIL}          test@example.com
${PHONE}          9999999999
${ADDRESS}        123 Test Street
${CITY}           Bengaluru
${POSTCODE}       560001
${FIRSTNAME}      Test
${LASTNAME}       User

*** Keywords ***
Setup Browser
    [Documentation]    Opens a browser at the base URL, maximises the window and accepts cookies if prompted.
    Open Browser    ${BASE_URL}    ${BROWSER}
    Maximize Browser Window
    Run Keyword And Ignore Error    Click Button    xpath=//button[contains(@id,'accept') or contains(@class,'accept')]

Select Random Product
    [Documentation]    Navigates to Women → Dresses and selects a random product from the list.
    Click Link    xpath=//a[contains(@title,'Ladies') or contains(text(),'Women')]
    Wait Until Page Contains Element    xpath=//a[contains(@title,'Dresses') or contains(text(),'Dresses')]    10s
    Click Link    xpath=//a[contains(@title,'Dresses') or contains(text(),'Dresses')]
    Wait Until Page Contains Element    css=.product-item    10s
    ${products}=    Get WebElements    css=.product-item
    ${count}=       Get Length    ${products}
    ${rand_index}=  Evaluate    random.randint(0, ${count} - 1)    random
    ${product}=     Set Variable    ${products}[${rand_index}]
    Click Element    ${product}
    Wait Until Page Contains Element    css=.product-article-info    10s
    Run Keyword And Ignore Error    Click Element    css=select[class*='select']
    Run Keyword And Ignore Error    Click Element    css=select[class*='select'] option:nth-child(2)

Add To Bag And Go To Checkout
    [Documentation]    Adds selected item to bag, views the mini-cart, and proceeds to checkout.
    Click Button    xpath=//button[contains(@class,'add-to-cart')]
    Wait Until Page Contains Element    css=.mini-cart or xpath=//div[contains(@class,'mini-cart')]    10s
    Click Element    xpath=//a[contains(@class,'go-to-cart') or contains(@href,'cart')]
    Wait Until Page Contains Element    xpath=//button[contains(@class,'checkout') or contains(text(),'Checkout')]    10s
    Click Button    xpath=//button[contains(@class,'checkout') or contains(text(),'Checkout')]

Fill Guest Checkout Details
    [Documentation]    Fills out guest checkout form with test data; adjust locators to match site.
    Wait Until Page Contains Element    id=email or css=input[name='email']    10s
    Run Keyword And Ignore Error    Input Text    id=email    ${EMAIL}
    Run Keyword And Ignore Error    Input Text    id=phone    ${PHONE}
    Run Keyword And Ignore Error    Input Text    id=firstname    ${FIRSTNAME}
    Run Keyword And Ignore Error    Input Text    id=lastname    ${LASTNAME}
    Run Keyword And Ignore Error    Input Text    id=address or name=street1    ${ADDRESS}
    Run Keyword And Ignore Error    Input Text    id=city or name=city    ${CITY}
    Run Keyword And Ignore Error    Input Text    id=postcode or name=postcode    ${POSTCODE}
    Click Button    xpath=//button[@type='submit' or contains(@class,'continue')]

Validate Order Summary
    [Documentation]    Confirms that order summary page is displayed.
    Wait Until Page Contains Element    xpath=//h1[contains(.,'Order') or contains(.,'Summary')]    20s
    Page Should Contain    Order

APICall And Schema Validation
    [Arguments]    ${endpoint}    ${schema_file}    ${method}=GET    ${payload}=None
    [Documentation]    Sends an API request to the given endpoint and validates the JSON response against a local schema (Swagger‑like).
    Create Session    booking    ${BASE_URL}
    ${resp}=    Run Keyword If    '${method}'=='GET'    Get    booking    ${endpoint}    headers={'Accept':'application/json'}    ELSE    Post    booking    ${endpoint}    json=${payload}    headers={'Content-Type':'application/json'}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${body}=    To JSON    ${resp.content}
    ${schema}=    Load JSON From File    ${schema_file}
    Validate Json Against Schema    ${body}    ${schema}

*** Test Cases ***
Complete Booking Flow
    [Documentation]    End‑to‑end test covering product selection, checkout and schema‑validated API calls.
    [Tags]    Booking    E2E
    Select Random Product
    Add To Bag And Go To Checkout
    Fill Guest Checkout Details
    Validate Order Summary
    # Sample API and schema validations; adapt endpoints and schemas as needed.
    APICall And Schema Validation    /web-api/products    ${CURDIR}/schemas/product_schema.json    GET
    APICall And Schema Validation    /web-api/carts    ${CURDIR}/schemas/cart_schema.json    POST    payload={}
