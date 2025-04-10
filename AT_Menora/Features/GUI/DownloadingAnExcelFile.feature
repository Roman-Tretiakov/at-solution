@JN @MenoraTrading @ContactMenegment @MEN-12 @DownloadingAnExcelFile
Feature: Downloading an Excel File
    As an authorized user of Menora-Trading system
    I want to download an Excel file containing partner contacts
    So that I can analyze and manage contact data offline

@p1 @positive @smoke
Scenario Outline: Successful download of Excel file
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I click the "Import" button
	And I upload <format> Excel file
	Then The Excel file should start downloading
	And The downloaded file should contain all relevant partner contacts
Examples: 
| format |
| xls    |
| xlsx   |

@p1 @positive @smoke
Scenario Outline: Successful download of Excel file without non-required fields
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I click the "Import" button
	And I upload <format> Excel file with empty non-required fields 
	Then The Excel file should start downloading
	And The downloaded file should contain all relevant partner contacts
Examples: 
| format |
| xls    |
| xlsx   |

@p2 @negative
Scenario: Attempt to download an Excel file without contacts
	Given I am logged in as an authorized user
	And I navigate to the Companies page
	And There are no contacts available
	When I click on the "Import" button
	Then I should see an error message "No contacts available to download"

@p2 @positive
Scenario: Import file with specific columns selected
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I select specific columns such as "Name", "Email", and "Phone Number"
	And I click the "Import" button
	Then The Excel file should start downloading
	And The downloaded file should only contain the selected columns

@p3 @positive
Scenario: Import file after applying filters
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I apply filters such as "Country = Russia" and "Status = Active"
	And I click the "Import" button
	Then The Excel file should start downloading
	And The downloaded file should contain only filtered partner contacts

@p1 @negative
Scenario: Unauthorized user attempts to download Excel file
	Given I am not logged into the Menora-Trading system
	When I try to access the Companies page and click the "Import" button
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p2 @negative
Scenario: Insufficient permissions to download Excel file
	Given I am logged into the Menora-Trading system as a regular user
	And I do not have permission to download Excel files
	When I navigate to the Companies page and click the "Import" button
	Then An error message indicating insufficient permissions should be displayed
	And The Excel file should not start downloading

@p3 @negative
Scenario: No contacts available to download
	Given I am logged into the Menora-Trading system as an admin
	And There are no partner contacts in the system
	When I navigate to the Companies page and click the "Import" button
	Then An error message indicating there are no contacts to download should be displayed
	And The Excel file should not start downloading

@p3 @negative
Scenario: Invalid column selection for download
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I select an invalid combination of columns
	And I click the "Import" button
	Then An error message indicating invalid column selection should be displayed
	And The Excel file should not start downloading

@p3 @positive
Scenario: Large number of contacts causing timeout
	Given I am logged into the Menora-Trading system as an admin
	And There is a large number of partner contacts in the system
	When I click the "Import" button
	Then The system should display a progress bar or notification indicating the time remaining
	And The Excel file should eventually start downloading after processing completes

@p3 @positive
Scenario: Download an Excel file with a large number of contacts
	Given I am logged in as an authorized user
	And I navigate to the Companies page
	And There are more than 1000 contacts available
	When I click on the "Import" button
	Then An Excel file named "LargeContactsList.xlsx" should be downloaded
	And The file should contain all available contacts

@p3 @positive
Scenario: Download interruption due to network issues
	Given I am logged into the Menora-Trading system as an admin
	And I have initiated the download of an Excel file
	When The network connection is lost during the download process
	Then The system should notify about the interrupted download
	And Provide an option to resume or restart the download

@p2 @negative
Scenario: Incorrect file format downloaded
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Companies page
	When I click the "Import" button
	But Due to a system error, a different file format (e.g., CSV) is downloaded instead
	Then The system should detect the mismatch and prompt for redownload
	And The correct Excel file should be made available for download
