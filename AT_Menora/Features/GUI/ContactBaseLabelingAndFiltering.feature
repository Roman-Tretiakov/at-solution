@JN @MenoraTrading @ContactBaseLabelingAndFiltering @MEN-527
Feature: Contact base labeling & filtering
       As a marketing manager
       I want to add labels to contact groups during import
       So that I can easily filter and target specific contact groups for campaigns

@p1 @positive @smoke
Scenario: Add label during contact import process
    Given User is on Contacts page
    When User clicks "Import" button and selects contact file
    Then Import dialog shows "Label/Description" input field
    And User can enter label text like "База Октябрь 2025"
	And All contacts from the file are tagged with this label upon import

@p2 @positive
Scenario: Filter contacts by label on Contacts page
    Given Multiple contact groups with different labels exist:
        | Label               | Contact Count |
        | База Октябрь 2025   | 150           |
        | База от партнера XYZ| 75            |
        | Тестовая база       | 25            |
    When User applies label filter with value "База Октябрь 2025"
    Then Only contacts with matching label are displayed
    And Table shows exactly 150 contacts
    And Filter criteria is visible in UI

@p1 @positive
Scenario: Use label filter in mass sending interface
    Given User is on Scheduled Activities page
    When Creating new mass sending campaign
    Then Filter options include "Label" criteria
    And User can select label like "База от партнера XYZ"
    And Campaign targets only contacts with specified label

@p2 @positive
Scenario: Multiple label filtering combinations
    Given Contacts have various labels and other attributes
    When User applies combined filters:
        | Field     | Value              | Operator |
        | label     | "База Октябрь 2025"| eq       |
        | status    | "Interested"       | eq       |
        | messenger | "Telegram"         | eq       |
    Then System displays contacts matching all criteria
    And Filter uses logical AND for multiple conditions

@p3 @positive
Scenario: Label persistence after contact updates
    Given Contact has label "База Октябрь 2025"
    When User edits contact information (phone, name, etc.)
    Then Label remains unchanged after update
    And Contact retains original import group identification

@p2 @positive
Scenario: Import without label specification
    Given User is importing contacts
    When User leaves label field empty
    And Proceeds with import
    Then Contacts are imported successfully without label
    And Contacts appear in "Unlabeled" or default category
    And Can still be filtered (label is null or empty)

@p3 @positive
Scenario: Label editing for imported contact group
    Given Group of contacts with label "Старая база"
    When User wants to update label to "Актуальная база 2025"
    Then System provides bulk label editing functionality
    And All contacts in group receive updated label

@p2 @negative
Scenario: Handle special characters in labels
    Given User tries to import with label containing special characters
    When Label contains: "База #2025 & Партнеры+"
    Then System accepts the label with special characters
    And Filtering works correctly with special characters
    And No SQL injection or security issues occur

@p3 @positive
Scenario: Label length and validation
    Given User enters very long label (200+ characters)
    When System validates label input
    Then Reasonable length limits are enforced (e.g., 100 chars)
    And User receives appropriate validation message
    And System suggests optimal label length