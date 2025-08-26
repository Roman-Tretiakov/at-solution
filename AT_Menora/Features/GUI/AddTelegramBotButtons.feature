@JN @MenoraTrading @TelegramBotButtons @MEN-382
Feature: Add Telegram Bot Buttons: "Grain Prices" and "Collection Points"
       As a Telegram bot user
       I want quick access to grain prices and collection points information
       So that I can get relevant agricultural information instantly

@p1 @positive @smoke
Scenario: User requests grain prices via button
    Given User opens Menora Trading Telegram bot
    When User clicks "Grain Prices" button
    Then Bot displays current prices in format:
        """
        🌾 Цены на зерно:
        Пшеница 2 класс - 6200 грн/т
        Кукуруза - 5900 грн/т
        Ячмень - 5700 грн/т
        """
    And Prices are fetched from actual database

@p1 @positive
Scenario: User requests collection points via button
    Given User opens Menora Trading Telegram bot
    When User clicks "Collection Points" button
    Then Bot displays collection points in format:
        """
        📍 Пункты приема:
        ТИС-Зерно
        Бориваж
        ТИС-Минудобрения
        """
    And List is fetched from predefined system configuration

@p2 @positive
Scenario: Buttons appear in main menu
    Given User starts conversation with bot using "/start"
    Then Bot displays main menu with two buttons:
        | Button Text        |
        | Цены на зерно      |
        | Пункты приема      |
    And Buttons are always available during conversation

@p2 @positive
Scenario: Database connection available for prices
    Given Database is online and accessible
    When User requests grain prices
    Then Bot fetches real-time prices from database
    And Displays current market values
    And Timestamp indicates data freshness

@p2 @negative
Scenario: Empty prices database
    Given Prices table is empty
    When User requests grain prices
    Then Bot displays informative message:
        "Информация о ценах временно недоступна"
    And Suggests trying again later

@p2 @negative
Scenario: Empty collection points configuration
    Given Collection points list is empty in configuration
    When User requests collection points
    Then Bot displays message:
        "Информация о пунктах приема временно недоступна"
    And Suggests contacting support