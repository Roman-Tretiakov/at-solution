@JN @MenoraTrading @AnalyticsEngagementMetrics @MEN-499
Feature: Create new analytics chart and prepare backend data for contact engagement metrics
       As a marketing analyst
       I want to visualize contact engagement and system performance metrics with flexible filtering
       So that I can analyze campaign effectiveness across different messengers and time periods

@p1 @positive @smoke
Scenario: Display Messages Sending chart with all metrics
	Given User is on Analytics Engagement dashboard
	When Messages Sending chart is loaded
	Then Chart displays all required metrics:
	| Metric        |
	| Sent          |
	| Delivered     |
	| Read          |
	| Replies       |
	| Conversations |
	And Each metric is visually distinct in the chart

@p1 @positive
Scenario: Display Sales Pipeline chart with engagement funnel
	Given User is on Analytics Engagement dashboard
	When Sales Pipeline chart is loaded
	Then Chart displays engagement funnel metrics:
	| Metric              |
	| Total send Contacts |
	| Delivered Contacts  |
	| Messages Read       |
	| Entered Dialog      |
	| Showed Interest     |
	| Ready Cooperate     |

@p2 @positive
Scenario: Filter data by all activities timeframe
	Given User selects "All activities" time filter
	When Analytics data is loaded
	Then System displays metrics for entire history
	And All charts show cumulative data from system inception
	And No date range limitations are applied

@p2 @positive
Scenario: Filter data by specific date
	Given User selects specific date "2024-01-15"
	When Analytics data is loaded
	Then System displays metrics only for selected date
	And All charts show data for 2024-01-15 only
	And Time range is clearly indicated in UI

@p1 @positive
Scenario: Filter data by Telegram channel
	Given User selects "Telegram" channel filter
	When Analytics data is loaded
	Then All charts show data only for Telegram messenger
	And Metrics exclude Viber and WhatsApp data
	And Chart titles indicate "Telegram" filter

@p1 @positive
Scenario: Filter data by Viber channel
	Given User selects "Viber" channel filter
	When Analytics data is loaded
	Then All charts show data only for Viber messenger
	And Metrics exclude Telegram and WhatsApp data
	And Chart titles indicate "Viber" filter

@p1 @positive
Scenario: Filter data by WhatsApp channel
	Given User selects "WhatsApp" channel filter
	When Analytics data is loaded
	Then All charts show data only for WhatsApp messenger
	And Metrics exclude Telegram and Viber data
	And Chart titles indicate "WhatsApp" filter

@p2 @positive
Scenario: Combine channel and date filters
	Given User selects "Telegram" channel and specific date "2024-01-15"
	When Analytics data is loaded
	Then All charts show Telegram data for 2024-01-15 only
	And Filters are applied correctly in combination
	And UI reflects both active filters

@p1 @positive
Scenario: Filter for last 3 days excluding current day
	Given Current date is 2024-01-20
	When User selects "Last 3 days (excluding today)" filter
	Then System loads data for period: 2024-01-17 to 2024-01-19
	And Today's data (2024-01-20) is excluded
	And Charts show metrics for 3-day period only

@p1 @positive
Scenario: Filter for last 3 days including current day
	Given Current date is 2024-01-20
	When User selects "Last 3 days (including today)" filter
	Then System loads data for period: 2024-01-18 to 2024-01-20
	And Today's partial data is included
	And Charts show metrics for 3-day period

@p1 @positive
Scenario: Filter for current day only
	Given Current date is 2024-01-20
	When User selects "Today" filter
	Then System loads data for 2024-01-20 only
	And All metrics reflect current day's activity
	And Real-time updates may be available

@p3 @positive
Scenario: Verify backend data aggregation for Messages Sending chart
	Given Backend processes analytics request
	When Generating Messages Sending chart data
	Then System aggregates correct metrics:
	| Metric        | Calculation                                  |
	| Sent          | COUNT(*) WHERE message_sent = true           |
	| Delivered     | COUNT(*) WHERE delivery_status = 'delivered' |
	| Read          | COUNT(*) WHERE read_status = true            |
	| Replies       | COUNT(*) WHERE reply_received = true         |
	| Conversations | COUNT(DISTINCT conversation_id)              |

@p3 @positive
Scenario: Verify backend data aggregation for Sales Pipeline chart
	Given Backend processes analytics request
	When Generating Sales Pipeline chart data
	Then System aggregates correct contact metrics:
	| Metric              | Calculation                                              |
	| Total send Contacts | COUNT(DISTINCT phone_number)                             |
	| Delivered Contacts  | COUNT(DISTINCT phone_number WHERE delivered)             |
	| Messages Read       | COUNT(DISTINCT phone_number WHERE read)                  |
	| Entered Dialog      | COUNT(DISTINCT phone_number WHERE replied)               |
	| Showed Interest     | COUNT(DISTINCT phone_number WHERE status = 'Interested') |
	| Ready Cooperate     | COUNT(DISTINCT phone_number WHERE status = 'Succeeded')  |

@p2 @positive
Scenario: Empty state handling for no data periods
	Given Selected time period has no message activity
	When Analytics data is loaded
	Then Charts display "No data available" message
	And All metrics show zero values
	And UI remains functional for other filters

@p3 @positive
Scenario: Timezone handling in date filters
	Given User is in different timezone (UTC+2)
	When Applying date filters
	Then System correctly converts timezone for data aggregation
	And Date boundaries align with user's local time
	And No data duplication or loss across timezones

@p2 @negative
Scenario: Invalid date range handling
	Given User selects invalid date range (end before start)
	When Attempting to load analytics data
	Then System displays validation error
	And Charts show appropriate error state
	And User can correct the date range

@p3 @positive
Scenario: Real-time data updates for current day filter
	Given User has "Today" filter applied
	When New messages are sent or received
	Then Charts update in near real-time
	And Metrics reflect latest activity
	And UI indicates data is live

@p1 @positive @smoke @AnalyticsDataAggregation
Scenario: Combine pre-aggregated and real-time data for conversations metric
    Given Pre-aggregated data for 2024-01-15 to 2024-01-19: 100 conversations
    And Real-time data for current day 2024-01-20: 10 conversations
    When User selects date range "2024-01-15 to 2024-01-20"
    Then System displays total: 110 conversations
    And Combines pre-aggregated (100) + real-time (10) correctly

@p2 @positive @AnalyticsDataAggregation
Scenario: Calculate metrics for range excluding current day
    Given Pre-aggregated data for 2024-01-15 to 2024-01-19: 100 conversations
    And Real-time data for current day 2024-01-20: 15 conversations
    When User selects "Last 3 days excluding today" (2024-01-17 to 2024-01-19)
    Then System displays only pre-aggregated data: 60 conversations (example)
    And Excludes current day real-time data completely

@p1 @positive @AnalyticsDataAggregation
Scenario: Calculate metrics for range including current day
    Given Pre-aggregated data for 2024-01-17 to 2024-01-19: 75 conversations
    And Real-time data for current day 2024-01-20: 8 conversations
    When User selects "Last 3 days including today" (2024-01-18 to 2024-01-20)
    Then System displays total: 83 conversations
    And Combines pre-aggregated + real-time for complete range

@p2 @positive @AnalyticsDataAggregation
Scenario: Multiple metrics combination with mixed data sources
    Given Pre-aggregated data for 2024-01-15 to 2024-01-19:
        | Metric     | Value |
        | Sent       | 500   |
        | Delivered  | 480   |
        | Read       | 450   |
    And Real-time data for current day 2024-01-20:
        | Metric     | Value |
        | Sent       | 50    |
        | Delivered  | 45    |
        | Read       | 40    |
    When User selects date range "2024-01-15 to 2024-01-20"
    Then System displays combined metrics:
        | Metric     | Total |
        | Sent       | 550   |
        | Delivered  | 525   |
        | Read       | 490   |

@p3 @positive @AnalyticsDataAggregation
Scenario: Handle partial current day in custom date range
    Given Pre-aggregated data for 2024-01-15 to 2024-01-19: 200 messages sent
    And Real-time data for current day 2024-01-20 (until 14:00): 25 messages sent
    When User selects custom range "2024-01-15 to 2024-01-20"
    Then System displays total: 225 messages sent
    And Includes partial current day data correctly

@p2 @positive @AnalyticsDataAggregation
Scenario: Sales pipeline metrics with combined data sources
    Given Pre-aggregated Sales Pipeline data for 2024-01-15 to 2024-01-19:
        | Metric             | Value |
        | Total send Contacts | 200  |
        | Delivered Contacts  | 180  |
        | Entered Dialog      | 50   |
    And Real-time Sales Pipeline data for current day 2024-01-20:
        | Metric             | Value |
        | Total send Contacts | 25   |
        | Delivered Contacts  | 20   |
        | Entered Dialog      | 8    |
    When User selects date range "2024-01-15 to 2024-01-20"
    Then System displays combined Sales Pipeline metrics:
        | Metric             | Total |
        | Total send Contacts | 225  |
        | Delivered Contacts  | 200  |
        | Entered Dialog      | 58   |

@p3 @positive @AnalyticsDataAggregation
Scenario: Cross-channel aggregation with mixed data sources
    Given Pre-aggregated Telegram data for 2024-01-15 to 2024-01-19: 300 messages
    And Pre-aggregated WhatsApp data for 2024-01-15 to 2024-01-19: 200 messages
    And Real-time Telegram data for current day 2024-01-20: 30 messages
    And Real-time WhatsApp data for current day 2024-01-20: 20 messages
    When User selects "All channels" and date range "2024-01-15 to 2024-01-20"
    Then System displays total: 550 messages
    And Correctly sums across channels and data sources

@p2 @negative @AnalyticsDataAggregation
Scenario: No pre-aggregated data for selected historical range
    Given No pre-aggregated data exists for 2024-01-01 to 2024-01-05
    And Real-time data for current day 2024-01-20: 15 conversations
    When User selects date range "2024-01-01 to 2024-01-20"
    Then System handles missing historical data gracefully
    And Uses only real-time data for current day: 15 conversations
    And Displays appropriate warning about incomplete historical data

@p3 @positive @AnalyticsDataAggregation
Scenario: Midnight boundary handling in data aggregation
    Given Current time is 2024-01-20 23:59:00
    And Pre-aggregated data for 2024-01-15 to 2024-01-19: 400 messages
    And Real-time data for 2024-01-20 (until 23:59): 45 messages
    When User selects date range "2024-01-15 to 2024-01-20"
    Then System correctly includes full current day data
    And Total displays: 445 messages
    And No data loss at day boundaries

@p2 @positive @AnalyticsDataAggregation
Scenario: Real-time data updates during current day
    Given User has date range "2024-01-18 to 2024-01-20" applied
    And Initial real-time data shows 20 conversations for 2024-01-20
    When New conversation is created at 14:30
    Then System updates real-time data to 21 conversations
    And Total count increases by 1
    And UI reflects the change without full page reload

@p3 @positive @AnalyticsDataAggregation
Scenario: Data consistency after daily aggregation job
    Given Current day 2024-01-20 with real-time data: 35 conversations
    And Pre-aggregated data for 2024-01-15 to 2024-01-19: 150 conversations
    When Daily aggregation job runs at midnight
    Then Real-time data for 2024-01-20 becomes pre-aggregated
    And Next day real-time data starts fresh
    And Historical queries remain consistent

@p2 @positive @AnalyticsDataAggregation
Scenario: Filter combination with mixed data sources
    Given Pre-aggregated Telegram data for 2024-01-15 to 2024-01-19: 250 messages
    And Real-time Telegram data for current day 2024-01-20: 30 messages
    And Pre-aggregated WhatsApp data for 2024-01-15 to 2024-01-19: 150 messages
    And Real-time WhatsApp data for current day 2024-01-20: 20 messages
    When User selects "Telegram only" and date range "2024-01-15 to 2024-01-20"
    Then System displays only Telegram data: 280 messages
    And Correctly filters by channel while combining data sources

@p3 @positive @AnalyticsDataAggregation
Scenario: Performance with large date ranges
    Given Pre-aggregated data for 365 days: 50,000 conversations
    And Real-time data for current day: 25 conversations
    When User selects 1-year date range including current day
    Then System loads combined data within 3 seconds
    And Query efficiently combines pre-aggregated and real-time tables
    And UI remains responsive