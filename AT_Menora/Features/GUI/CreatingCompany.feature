@JN @MenoraTrading @ContactMenegment @MEN-20 @CreatingCompany
Feature: Creating Company
    As an authorized user of Menora-Trading system
    I want to create a new company record with partner contact details
    So that I can manage and track business relationships effectively

@p1 @positive @smoke
Scenario: Successfully create a new company record
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I fill in all the required fields:
      | Field              | Value            |
      | Area               | Kyiv Oblast      |
      | District           | Boryspil         |
      | Locality           | Boryspil         |
      | EDRPOU Code        | 12345678         |
      | Enterprise Name    | Example Company  |
      | Director           | John Doe         |
      | Mobile Phone       | +380501234567    |
    And I click the "Create" button
    Then The new company record should be created in the database
    And The company record should be displayed in the Contacts table

@p2 @positive
Scenario: Successful creation without optional fields
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I fill in all the required fields
    And I don't optionally provide additional information (e.g., Email, Website)
    And I click the "Create" button
    Then The new company record should be created with both required and optional fields
    And The company record should be displayed in the Contacts table with the provided details

@p2 @negative
Scenario: Missing required fields when creating a company record
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I leave one or more required fields empty (e.g., Enterprise Name)
    And I click the "Create" button
    Then An error message indicating the missing required fields should be displayed
    And The new company record should not be created

@p2 @negative
Scenario: Duplicate EDRPOU code detected
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I enter an EDRPOU code that already exists in the database
    And I click the "Create" button
    Then An error message indicating the duplicate EDRPOU code should be displayed
    And The new company record should not be created

@p3 @negative
Scenario: Creation of a company record with a very long enterprise name
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I enter a very long enterprise name (exceeding character limit)
    And I click the "Create" button
    Then An error message indicating the maximum length exceeded should be displayed
    And The new company record should not be created

@p3 @positive
Scenario: Timeout during company record creation
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I stay idle on the page for more than the session timeout period
    And I attempt to save the company record
    Then I should be prompted to reauthenticate due to session expiration
    And The company record should not be created until successful reauthentication

@p3 @negative
Scenario: Creation of a company record with special characters in fields
    Given I am logged into the Menora-Trading system as an admin
    And I have navigated to the Companies page
    When I click the "Create" button
    And I enter special characters (e.g., "<script>") in one of the fields
    And I click the "Create" button
    Then An error message indicating invalid characters should be displayed
    And The new company record should not be created

