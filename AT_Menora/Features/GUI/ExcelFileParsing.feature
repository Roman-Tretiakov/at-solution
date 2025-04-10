@JN @MenoraTrading @ContactMenegment @MEN-13 @ExcelFileParsing
Feature: Excel File Parsing
    As an authorized user of the Menora-Trading system
    I want to parse Excel files with partner data
   So that I can display and manage this data in the Contacts table

@p1 @positive @smoke
Scenario: Successful parsing of valid Excel file
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded a valid Excel file with partner data
	When I initiate the parsing process
	Then The Excel file should be successfully parsed
	And The partner data should be displayed in the Contacts table

@p2 @positive
Scenario: Parsing Excel file with specific sheet selected
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with multiple sheets
	When I select a specific sheet and initiate the parsing process
	Then Only the data from the selected sheet should be parsed
	And The corresponding partner data should be displayed in the Contacts table

@p2 @positive
Scenario: Parse an Excel file with missing optional fields
	Given I am logged in as an authorized user
	And I navigate to the Contacts page
	When I upload an Excel file named "MissingFields.xlsx" with some optional fields missing
	Then The data should be parsed successfully
	And The available data should be displayed in the Contacts table
	And Missing fields should be left blank

@p3 @positive
Scenario: Parsing Excel file with custom delimiter
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with a custom delimiter (e.g., semicolon)
	When I specify the custom delimiter and initiate the parsing process
	Then The Excel file should be successfully parsed using the specified delimiter
	And The partner data should be displayed in the Contacts table

@p1 @negative
Scenario: Unauthorized user attempts to parse Excel file
	Given I am not logged into the Menora-Trading system
	When I try to upload and parse an Excel file
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p2 @negative
Scenario: Uploading an unsupported file type
	Given I am logged into the Menora-Trading system as an admin
	When I attempt to upload a file with an unsupported format (e.g., PDF)
	Then An error message indicating the unsupported file type should be displayed
	And The file should not be parsed

@p2 @negative
Scenario: Attempt to parse an Excel file with corrupted data
	Given I am logged in as an authorized user
	And I navigate to the Contacts page
	When I upload an Excel file named "CorruptedData.xlsx"
	Then I should see an error message "Data corruption detected"

@p3 @negative
Scenario: Parsing an Excel file with missing mandatory columns
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with missing mandatory columns (e.g., Name, Email)
	When I initiate the parsing process
	Then An error message indicating the missing mandatory columns should be displayed
	And The file should not be parsed

@p3 @negative
Scenario: Parsing an Excel file with invalid data types
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with invalid data types (e.g., string in numeric field)
	When I initiate the parsing process
	Then An error message indicating the invalid data types should be displayed
	And The file should not be parsed

@p3 @positive
Scenario: Parsing a very large Excel file
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded a very large Excel file (e.g., over 100 MB)
	When I initiate the parsing process
	Then The system should display a progress bar or notification indicating the time remaining
	And The Excel file should eventually be parsed and the data displayed in the Contacts table

@p3 @positive
Scenario: Parse a large Excel file with multiple sheets
	Given I am logged in as an authorized user
	And I navigate to the Contacts page
	When I upload a large Excel file named "LargeFileWithSheets.xlsx"
	Then The data from all sheets should be parsed successfully
	And The parsed data should be combined and displayed in the Contacts table

@p3 @positive
Scenario: Parsing an Excel file with duplicate entries
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with duplicate partner entries
	When I initiate the parsing process
	Then The system should identify and handle duplicates appropriately (e.g., merge or skip)
	And The resulting data in the Contacts table should reflect the handling of duplicates

@p3 @positive
Scenario: Parsing an Excel file with encoding issues
	Given I am logged into the Menora-Trading system as an admin
	And I have uploaded an Excel file with encoding issues (e.g., non-UTF8 characters)
	When I initiate the parsing process
	Then The system should attempt to auto-detect and convert the encoding
	And If successful, the data should be parsed and displayed in the Contacts table
	And If unsuccessful, an error message indicating the encoding issue should be displayed