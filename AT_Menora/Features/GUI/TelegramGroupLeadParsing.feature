@JN @MenoraTrading @TelegramGroupLeadParsing @Manual @MEN-528
Feature: Telegram Group Lead Parsing
       As a sales manager
       I want to automatically parse potential leads from specified Telegram groups
       So that I can efficiently collect and manage leads from relevant agricultural communities

@p1 @positive @smoke
Scenario: Parse leads from specified Telegram groups
    Given System is configured to monitor Telegram groups
    When Automatic parsing job runs for group "https://t.me/agrotender_zerno"
    Then System extracts potential leads with contact information
    And Leads are added to Leads page with proper source identification

@p1 @positive
Scenario: Automatically assign source label to parsed leads
    Given System parses leads from Telegram group
    When Leads are imported into system
    Then Each lead receives source label "База из группы: agrotender_zerno, Oct 2025"
    And Label format includes group name and timestamp
    And Label is visible in lead details

@p2 @positive
Scenario: Parse and extract contact information from messages
    Given Telegram group contains messages with contact details
    When System processes group messages
    Then It extracts:
        | Information Type | Examples                    |
        | Phone numbers    | +380501234567, 0501234567   |
        | Names            | "Иван Иванов", "John Doe"   |
        | Company names    | "Агрофирма Зерно"           |
        | Email addresses  | "contact@agro.com"          |
    And Creates lead records with extracted data

@p1 @positive
Scenario: Display parsed leads on Leads page
    Given System has parsed leads from multiple Telegram groups
    When User navigates to Leads page
    Then All parsed leads are displayed in the table
    And Source label is visible in lead information
    And Leads have status "Parsed" initially

@p2 @positive
Scenario: Filter leads by Telegram source label
    Given Leads from different Telegram groups exist:
        | Group Source           | Lead Count |
        | agrotender_zerno       | 45         |
        | agro_rynok             | 32         |
        | kolossiumtrade         | 18         |
    When User applies filter "label = agrotender_zerno"
    Then Only leads from specified group are displayed
    And Table shows exactly 45 leads

@p3 @positive
Scenario: Parsing performance with large groups
    Given Telegram group with 10,000+ messages
    When System runs parsing process
    Then Process completes within reasonable time (under 30 minutes)
    And System handles rate limits and API restrictions
    And No data loss occurs during processing

@p1 @positive
Scenario: Use parsed leads in mass sending campaigns
    Given Leads parsed from Telegram groups with source labels
    When Creating mass sending campaign on Scheduled Activities page
    Then User can filter by Telegram source labels
    And Target specific lead groups like "agrotender_zerno"
    And Campaign reaches relevant audience

@p2 @negative
Scenario: Handle invalid Telegram group URLs
    Given User adds invalid Telegram group URL
    When System attempts to parse leads
    Then System validates URL format and accessibility
    And Shows appropriate error message
    And Skips invalid URLs during processing