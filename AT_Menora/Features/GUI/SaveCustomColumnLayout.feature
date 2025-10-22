@JN @MenoraTrading @SaveCustomColumnLayout @MEN-518
Feature: Save Custom Column Layout
       As a frequent user of Contacts page
       I want my pinned column layout to persist after page reload or re-login
       So that I don't have to reconfigure my preferred column arrangement repeatedly

@p1 @positive @smoke
Scenario: Pinned columns remain after page refresh
    Given User is on Contacts page with default column layout
    When User pins "Full Name" and "Phone numbers" columns to the left
    And User refreshes the page
    Then "Full Name" and "Phone numbers" columns remain pinned to the left
    And Column order matches previous configuration
    And No reset to default layout occurs

@p1 @positive
Scenario: Pinned columns persist after browser restart
    Given User has pinned "Status" and "Created at" columns to the left
    When User closes and reopens browser
    And Navigates to Contacts page again
    Then "Status" and "Created at" columns are still pinned to the left
    And Custom layout is restored from local storage

@p2 @positive
Scenario: Column layout persists after user logout and login
    Given User has custom column layout with pinned columns
    When User logs out of the system
    And Logs back in with same account
    And Navigates to Contacts page
    Then Previously pinned columns remain in their positions
    And Layout is user-specific and preserved

@p2 @positive
Scenario: Multiple columns pinning and order preservation
    Given User pins multiple columns in specific order:
        | Column Order | Column Name    |
        | 1            | Phone numbers  |
        | 2            | Status         |
        | 3            | Full Name      |
    When User refreshes the page
    Then Columns remain pinned in the same order:
        | Position | Column Name    |
        | 1        | Phone numbers  |
        | 2        | Status         |
        | 3        | Full Name      |
    And Order is exactly as previously configured

@p2 @positive
Scenario: Reset to default column layout
    Given User has custom pinned column layout
    When User clicks "Reset to default" option
    And Confirms the reset action
    Then All columns return to default positions
    And After refresh, default layout is preserved
    And Custom configuration is cleared from storage

@p3 @positive
Scenario: Column width preservation with pinned layout
    Given User adjusts width of pinned "Phone numbers" column
    And Pins it to the left
    When User refreshes the page
    Then "Phone numbers" column remains pinned
    And Column width is preserved at adjusted size
    And Both position and dimensions are saved

@p2 @negative
Scenario: Corrupted layout data recovery
    Given Browser has corrupted column layout data
    When User loads Contacts page
    Then System detects corrupted configuration
    And Falls back to default column layout

@p3 @positive
Scenario: Cross-device layout non synchronization
    Given User configures pinned columns on Desktop device
    When User accesses Contacts page on Mobile device
    Then Column layout is not synchronized across devices

@p2 @positive
Scenario: Layout preservation during browser session
    Given User has pinned columns during active session
    When User navigates away from Contacts page
    And Returns back to Contacts page
    Then Pinned columns remain in their positions
    And No data loss occurs during navigation

@p3 @positive
Scenario: Bulk operations with pinned columns
    Given User has pinned "Phone numbers" and "Status" columns
    When Performing bulk operations (select multiple contacts)
    Then Checkboxes remain accessible with pinned columns
    And Bulk operation buttons function correctly
    And Pinned layout doesn't interfere with functionality

@p2 @positive
Scenario: Column sorting with pinned layout
    Given User has pinned "Full Name" column to the left
    When User sorts by different columns (pinned and unpinned)
    Then Sorting works correctly for all columns
    And Pinned columns maintain their positions during sort
    And Sort indicators display properly