*** Settings ***
Library    SeleniumLibrary

*** Variables ***

*** Test Cases ***
LoginTest    
    # Create Webdriver    chrome    "C:\Program Files\chromedriver-win64\chromedriver.exe"
    Open Browser    https://www.nopcommerce.com/en/demo    chrome
    Click Link    xpath://span[normalize-space()='Log in']
    Input Text    id:Email    manga.kuna@gmail.com
    Input Text    id:password        Chiruta$119
    Click Element    xpath://input[@value='Log in']
    Close Browser


*** Keywords ***