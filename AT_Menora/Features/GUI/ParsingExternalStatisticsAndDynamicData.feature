@JN @MenoraTrading @Integration @MEN-27 @MEN-92 @ParsingExternalStatisticsAndDynamicData @TelegramGroupParser
Feature: Parsing external statistics and dynamic data

As an authorized user of the Menora-Trading system
  I want to automate the retrieval of current data from external sources
  So that Viber or Telegram bot can notify potential partners about product price levels

@p1 @positive @smoke
Scenario: Successful processing of a request for the current price
	Given The external source is available
	And There is information about the product with ID "12345" in the database
	When The bot sends a request to obtain the current price of the product with ID "12345"
	Then The response from the external source contains the current price
	And The price is successfully updated in the database

@p1 @positive @smoke
Scenario: Successful processing of a request for the current price from Telegram groups
	Given The external source of Telegram groups is available
    | tg_group |
    |          |
	And There is information about the product with ID "12345" in the database
	When The bot sends a request to obtain the current price of the product with ID "12345"
	Then The response from the external source contains the current price
	And The price is successfully updated in the database

@p1 @positive @smoke
Scenario: Successful data update and notification sending
	Given The external source is available
	And There is information about the product with ID "12345" in the database
	When The bot receives the current price of the product with ID "12345"
	And The price has changed compared to the previous record
	Then The bot formulates a message with the new price
	And The message is sent to the partner via Viber or Telegram

@p2 @negative
Scenario: Unavailability of the external source
	Given The external source is temporarily unavailable
	When The bot sends a request to obtain the current price of the product with ID "12345"
	Then A connection error occurs with the external source
	And The bot saves the error information in the logs
	And Sending a message to the partner is postponed until the next successful update

@p1 @positive @smoke
Scenario: Successfully receive external data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    Then the system should fetch the latest market prices from external sources
    And these prices should be shown in the Contact Details table

@p2 @positive
Scenario: Verify accuracy of received data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Verify Prices" button
    Then the system should compare the received data with the expected values
    And if the data is correct, it should be accepted

@p3 @positive
Scenario: Use external data to update pricing
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Use Pricing Adjustments" button
    Then the system should apply the price adjustments based on the received external data
    And the adjusted prices should be reflected in the Contact Details table

@p1 @negative
Scenario: Unable to receive external data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    But the system fails to receive the external data
    Then an error message indicating inability to receive external data should be displayed
    And the data should not be updated

@p2 @negative
Scenario: Inaccurate external data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Verify Prices" button
    But the received data is inaccurate
    Then an error message indicating incorrect data should be displayed
    And the data should not be accepted

@p3 @negative
Scenario: Failure to apply price adjustments
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Use Pricing Adjustments" button
    But the system fails to apply the price adjustments
    Then an error message indicating failure to apply the adjustments should be displayed
    And the prices should remain unchanged

@p3 @negative
Scenario: External source is down
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    But the external source is down
    Then an error message indicating that the external source is down should be displayed
    And the system should not be able to receive the external data

@p3 @negative
Scenario: Delayed data retrieval
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    But the system takes longer than usual to retrieve the external data
    Then a warning message indicating delayed data retrieval should be displayed
    And the system might not be able to receive the external data

@p1 @positive
Scenario: Successful data retrieval
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    Then the system should successfully fetch the latest market prices from external sources
    And these prices should be shown in the Contact Details table

@p2 @positive
Scenario: Accuracy verification
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Verify Prices" button
    Then the system should compare the received data with the expected values
    And if the data is correct, it should be accepted

@p3 @positive
Scenario: Price adjustment application
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Use Pricing Adjustments" button
    Then the system should apply the price adjustments based on the received external data
    And the adjusted prices should be reflected in the Contact Details table

@p1 @negative
Scenario: External data source is unavailable
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Receive External Data" button
    But the external data source is unavailable
    Then an error message indicating that the external data source is unavailable should be displayed
    And the system should not be able to receive the external data

@p2 @negative
Scenario: External data source provides outdated data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Verify Prices" button
    But the external data source provides outdated data
    Then an error message indicating outdated data should be displayed
    And the data should not be accepted

@p3 @negative
Scenario: External data source provides incorrect data
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Contacts page
    When I click on a specific contact in the Contacts table
    And I click the "Verify Prices" button
    But the external data source provides incorrect data
    Then an error message indicating incorrect data should be displayed
    And the data should not be accepted