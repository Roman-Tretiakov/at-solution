@JN @MenoraTrading @AnalyticsV2 @MEN-457
Feature: Analytics V2 Dashboard
       As a marketing analyst
       I want to view comprehensive, filterable analytics over campaigns and channels
       So that I can make data-driven decisions and optimize communication strategies

@p1 @positive @smoke
Scenario: View KPI tiles summary for selected period
    Given User is on Analytics V2 dashboard
    When API endpoint GET /analytics/v2/summary returns data
    Then System displays KPI tiles with metrics:
        | Tile          | Metric              |
        | Sent          | Total messages sent |
        | Delivered     | Delivery rate       |
        | Read          | Read messages       |
        | Replied       | Reply rate          |
        | Failure Rate  | Percentage          |
        | TTFR p50      | Median time         |
        | TTFR p95      | 95th percentile     |
    And All tiles show current values for selected filters

@p1 @positive
Scenario: Display funnel visualization by channel
    Given User is on Analytics V2 dashboard
    When API endpoint GET /analytics/v2/summary returns funnel data
    Then System displays funnel chart with stages:
        | Stage       | Description            |
        | Sent        | Messages sent          |
        | Delivered   | Successfully delivered |
        | Read        | Read by recipients     |
        | Replied     | Recipients replied     |
    And Funnel shows conversion rates per channel
    And Data is grouped by Telegram, Viber, WhatsApp

@p2 @positive
Scenario: View time-series chart with different intervals
    Given User is on Analytics V2 dashboard
    When User selects time interval "<interval>"
    And API endpoint GET /analytics/v2/timeseries returns data
    Then System displays time-series chart with "<interval>" granularity
    And Chart shows message metrics over time
    
Examples:
    | interval |
    | hour     |
    | day      |
    | week     |

@p2 @positive
Scenario: Group time-series data by different dimensions
    Given User is on Analytics V2 dashboard
    When User selects group by "<dimension>"
    And API endpoint GET /analytics/v2/timeseries returns grouped data
    Then System displays time-series chart grouped by "<dimension>"
    And Each dimension has distinct color in chart
    
Examples:
    | dimension    |
    | channel      |
    | accountType  |
    | SIM          |

@p2 @positive
Scenario: View error distribution with drill-down capability
    Given User is on Analytics V2 dashboard
    When API endpoint GET /analytics/v2/errors returns data
    Then System displays error distribution chart
    And User can click on error segments to view detailed error codes
    And Drill-down shows top error codes and descriptions

@p1 @positive
Scenario: Display top contributors table
    Given User is on Analytics V2 dashboard
    When System loads analytics data
    Then Top contributors table shows:
        | Category   | Columns                          |
        | SIM cards  | SIM ID, Messages, Success Rate   |
        | Accounts   | Account, Performance, Volume     |
        | Campaigns  | Campaign, Results, ROI           |
    And Table is sortable by different metrics

@p1 @positive
Scenario: Apply filters to analytics data
    Given User is on Analytics V2 dashboard
    When User applies filters:
        | Filter Type   | Value                    |
        | Date Range    | 2024-01-01 to 2024-01-31|
        | Channel       | Telegram                 |
        | Account Type  | Premium                  |
        | Campaign      | Winter Campaign          |
        | SIM Card      | SIM-123                  |
    Then All charts and KPI tiles update to reflect filtered data
    And API calls include filter parameters

@p2 @positive
Scenario: Use URL presets and shareable links
    Given User applies specific filter combination
    When System generates shareable URL
    Then URL contains all filter parameters
    And Another user opening URL sees same filtered view
    And Preset configurations are maintained

@p1 @positive
Scenario: Export analytics data to Excel
    Given User is on Analytics V2 dashboard with applied filters
    When User clicks "Export" button
    And API endpoint GET /analytics/v2/export is called
    Then System downloads XLSX file
    And File contains data aligned with current filters
    And Export includes all visible metrics and charts data

@p2 @positive
Scenario: React Query state management
    Given User navigates between dashboard sections
    When React Query hooks manage API calls
    Then Query keys are stable and properly invalidated
    And Responses are typed and validated
    And Cache prevents unnecessary API calls

@p3 @positive
Scenario: Performance optimization with lazy loading
    Given User opens Analytics V2 dashboard
    When Page loads
    Then Charts load lazily with skeleton placeholders
    And Large tables use virtualization
    And Initial load time is under 3 seconds

@p2 @positive
Scenario: Accessible charts and navigation
    Given User with accessibility needs
    When Interacting with analytics dashboard
    Then Charts have proper ARIA labels and descriptions
    And Tooltips are keyboard accessible
    And Color schemes meet contrast requirements

@p3 @positive
Scenario: Filter persistence across sessions
    Given User sets specific filters on dashboard
    When User leaves and returns to dashboard
    Then Previously applied filters are restored
    And Charts show same data view as before

@p2 @negative
Scenario: Handle API errors gracefully
    Given Analytics API endpoints are unavailable
    When User loads dashboard
    Then System displays appropriate error messages
    And Retry mechanisms are available
    And User can still interact with UI

@p3 @positive
Scenario: Real-time data updates
    Given User is viewing analytics dashboard
    When New data becomes available
    Then System can refresh data automatically
    And Updates are indicated to user
    And Charts animate transitions smoothly

@p3 @positive
Scenario: Large date range performance
    Given User selects 6-month date range
    When Loading time-series data
    Then System handles large datasets efficiently
    And Charts remain responsive
    And Data aggregation prevents overload