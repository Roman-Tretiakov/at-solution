using System.Globalization;

namespace AT_Menora.HelperProject
{
    public static class DateTimeHelper
    {
        /// <summary>
        /// Gets date in a specified format.
        /// If not date param given - the current date will be returned.
        /// </summary>
        /// <param name="date">current date +/-/without day </param>e
        /// <param name="format"></param>
        /// <returns>Date in requested format</returns>
        public static string GetDate(string date, string format = "dd/MM/yyyy")
        {
            if (date.Equals("current date"))
                date = GetCurrentDate(format);
            else if (date.Contains("current date") && (date.Contains('-') || date.Contains('+')))
            {
                var day = int.Parse(date.Split(' ')[2]);
                date = new DateTime(DateTime.Now.Ticks + day * TimeSpan.TicksPerDay).ToString(format,
                    CultureInfo.GetCultureInfo("en-US").DateTimeFormat);
            }

            return date;
        }

        /// <summary>
        /// Gets start and end dates of quarter for date.
        /// </summary>
        /// <param name="date"></param>
        /// <returns></returns>
        public static (DateTime FirstDayOfQuarter, DateTime LastDayOfQuarter) GetStartDateAndEndDateOfQuarter(this DateTime date)
        {
            var quarterNumber = (date.Month - 1) / 3 + 1;
            var firstDayOfQuarter = new DateTime(date.Year, (quarterNumber - 1) * 3 + 1, 1);
            var lastDayOfQuarter = firstDayOfQuarter.AddMonths(3).AddDays(-1);

            return (firstDayOfQuarter, lastDayOfQuarter);
        }

        /// <summary>
        /// Gets the nearest quarter's end for date.
        /// </summary>
        /// <param name="date"></param>
        /// <returns></returns>
        public static DateTime NearestQuarterEnd(this DateTime date) =>
            QuartersInYear(date.Year).Union(QuartersInYear(date.Year - 1)).Where(d => d < date.Date).MaxBy(d => d);

        /// <summary>
        /// Gets utc date in a specified format.
        /// If not date param given - the current date will be returned.
        /// </summary>
        /// <param name="date">current date +/-/without day </param>
        /// <param name="format"></param>
        /// <returns>Date in requested format</returns>
        public static string GetUtcDate(string date, string format = "dd/MM/yyyy")
        {
            if (date.Equals("current date"))
                date = GetCurrentUtcDate(format);
            else if (date.Contains("current date") && (date.Contains('-') || date.Contains('+')))
            {
                var day = int.Parse(date.Split(' ')[2]);
                date = new DateTime(DateTime.UtcNow.Ticks + day * TimeSpan.TicksPerDay).ToString(format,
                    CultureInfo.GetCultureInfo("en-US").DateTimeFormat);
            }

            return date;
        }

        /// <summary>
        /// Gets current date (today) in a specified format.
        /// </summary>
        /// <param name="format"></param>
        /// <returns></returns>
        public static string GetCurrentDate(string format = "dd/MM/yyyy") =>
            DateTime.Now.ToString(format, CultureInfo.GetCultureInfo("en-US").DateTimeFormat);

        /// <summary>
        /// Removes seconds from data with time.
        /// </summary>
        /// <param name="dateTime"></param>
        /// <returns></returns>
        public static DateTime RemoveSeconds(this DateTime dateTime) =>
            dateTime.AddSeconds(-dateTime.Second);

        /// <summary>
        /// Gets count of days for last monthsCount months.
        /// </summary>
        /// <param name="monthsCount"></param>
        /// <returns></returns>
        public static int GetCountOfDaysForLastMonths(int monthsCount)
        {
            var daysCount = DateTime.UtcNow.Day;

            for (var i = 1; i < monthsCount; i++)
            {
                var dateTime = DateTime.UtcNow.AddMonths(-i);
                daysCount += DateTime.DaysInMonth(dateTime.Year, dateTime.Month);
            }

            return daysCount;
        }

        /// <summary>
        /// Gets current date (today) in a specified format.
        /// </summary>
        /// <param name="format"></param>
        /// <returns></returns>
        public static string GetCurrentUtcDate(string format = "dd/MM/yyyy") =>
            DateTime.UtcNow.ToString(format, CultureInfo.GetCultureInfo("en-US").DateTimeFormat);

        /// <summary>
        /// Converts date to some format.
        /// </summary>
        /// <param name="date"></param>
        /// <param name="format"></param>
        /// <returns></returns>
        public static string ConvertDateByFormat(string date, string format) =>
            DateTime.ParseExact(date, format, CultureInfo.InvariantCulture).ToString();

        /// <summary>
        /// Compares two times and returns difference between them
        /// </summary>
        /// <param name="time1"></param>
        /// <param name="time2"></param>
        /// <param name="format">for example: "HH:mm:ss"</param>
        /// <returns>Difference in TimeSpan format</returns>
        public static TimeSpan CompareTimes(string time1, string time2, string format)
        {
            // Преобразование строк в объекты DateTime
            var dateTime1 = DateTime.ParseExact(time1, format, CultureInfo.InvariantCulture);
            var dateTime2 = DateTime.ParseExact(time2, format, CultureInfo.InvariantCulture);

            // Сравнение дат и возврат результата
            return dateTime1 - dateTime2;
        }

        /// <summary>
        /// Divides the year into quarters.
        /// </summary>
        /// <param name="year"></param>
        /// <returns></returns>
        private static List<DateTime> QuartersInYear(int year)
        {
            return new List<DateTime> {
                new(year, 3, 31),
                new(year, 6, 30),
                new(year, 9, 30),
                new(year, 12, 31),
            };
        }
    }
}