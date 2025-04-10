@JN @MenoraTrading @ContactMenegment @MEN-26 @ServiceToCheckIfAContactHasViberOrTelegram
Feature: Service to check if a contact has Viber or Telegram
  As an authorized user of Menora-Trading system
  I want to validate my contact list for Viber or Telegram numbers
  So that I can initiate communication with these contacts via these platforms

@p1 @positive @smoke
Scenario: Validating a single contact's phone number for Viber presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter a valid phone number known to be registered in Viber
  And I click on the "Check Viber Presence" button
  Then the service should return a positive response indicating the contact has Viber
  And a success message should be displayed: "Contact has Viber."

@p1 @positive
Scenario: Validating a single contact's phone number for Telegram presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter a valid phone number known to be registered in Telegram
  And I click on the "Check Telegram Presence" button
  Then the service should return a positive response indicating the contact has Telegram
  And a success message should be displayed: "Contact has Telegram."

@p1 @positive
Scenario: Bulk validation of contacts for Viber presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I upload a CSV file containing a list of valid phone numbers, some of which are known to be registered in Viber
  And I click on the "Bulk Check Viber Presence" button
  Then the service should return a report indicating which contacts have Viber
  And a success message should be displayed: "Contacts validated successfully. See the report for details."

@p1 @positive
Scenario: Bulk validation of contacts for Telegram presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I upload a CSV file containing a list of valid phone numbers, some of which are known to be registered in Telegram
  And I click on the "Bulk Check Telegram Presence" button
  Then the service should return a report indicating which contacts have Telegram
  And a success message should be displayed: "Contacts validated successfully. See the report for details."

@p2 @negative
Scenario: Validating an invalid phone number for Viber presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter an invalid phone number
  And I click on the "Check Viber Presence" button
  Then the service should return an error response indicating the phone number is invalid
  And an error message should be displayed: "Invalid phone number. Please enter a valid phone number."

@p2 @negative
Scenario: Validating an invalid phone number for Telegram presence
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter an invalid phone number
  And I click on the "Check Telegram Presence" button
  Then the service should return an error response indicating the phone number is invalid
  And an error message should be displayed: "Invalid phone number. Please enter a valid phone number."

@p2 @negative
Scenario: Validating a phone number not registered in Viber
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter a valid phone number not registered in Viber
  And I click on the "Check Viber Presence" button
  Then the service should return a negative response indicating the contact does not have Viber
  And a message should be displayed: "Contact does not have Viber."

@p2 @negative
Scenario: Validating a phone number not registered in Telegram
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter a valid phone number not registered in Telegram
  And I click on the "Check Telegram Presence" button
  Then the service should return a negative response indicating the contact does not have Telegram
  And a message should be displayed: "Contact does not have Telegram."

@p2 @negative
Scenario: Uploading an empty CSV file for bulk validation
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I upload an empty CSV file
  And I click on the "Bulk Check Viber Presence" button
  Then the service should return an error response indicating the CSV file is empty
  And an error message should be displayed: "CSV file is empty. Please upload a file containing valid phone numbers."

@p2 @negative
Scenario: Uploading an incorrectly formatted CSV file for bulk validation
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I upload a CSV file with incorrect formatting
  And I click on the "Bulk Check Viber Presence" button
  Then the service should return an error response indicating the CSV file is incorrectly formatted
  And an error message should be displayed: "Incorrectly formatted CSV file. Please ensure the file contains valid phone numbers."

@p3 @negative
Scenario: Validating a phone number with temporary network issues
  Given I am logged into the Menora-Trading system as an admin
  And I navigate to the Contacts Validation page
  When I enter a valid phone number known to be registered in Viber
  And there are temporary network issues affecting the validation service
  And I click on the "Check Viber Presence" button
  Then the service should retry the request a few times
  And eventually return a timeout error
  And an error message should be displayed: "Temporary network issue. Please try again later."
