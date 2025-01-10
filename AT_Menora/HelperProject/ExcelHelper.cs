using ExcelDataReader;
using System.Data;

namespace AT_Menora.HelperProject
{
    /// <summary>
    /// For work with Excel file, file must be opened by GetExcelProcessThread or created.
    /// Finally Excel File Process must be closed by CloseExcelProcessThread.
    /// </summary>
    public class ExcelHelper
    {
        private IExcelDataReader _excel;

        /// <summary>
        /// Gets name of opened file.
        /// </summary>
        /// <returns></returns>
        public string GetOpenedFileName() =>
            _excel.Name;

        /// <summary>
        /// Gets all sheet rows by name.
        /// </summary>
        /// <param name="sheetName">First sheet is default.</param>
        /// <returns></returns>
        public DataRowCollection GetRowsAtSheetByName(string sheetName = null) =>
            _excel.AsDataSet().Tables[sheetName ?? _excel.Name].Rows;

        /// <summary>
        /// Gets row by index.
        /// </summary>
        /// <param name="rowIndex"></param>
        /// <returns></returns>
        public DataRow GetRowByIndex(int rowIndex) =>
            GetRowsAtSheetByName()[rowIndex];

        /// <summary>
        /// Checks if the sheet of row contains value.
        /// </summary>
        /// <param name="value"></param>
        /// <param name="rowIndex">Default row - columns row.</param>
        /// <returns></returns>
        public bool DoesSheetRowContainValue(string value, int rowIndex = 0) =>
            value.All(sheet => GetRowByIndex(rowIndex).ItemArray
                .Any(field => field.Equals(value)));

        /// <summary>
        /// Closes ExcelDriver.
        /// </summary>
        public void CloseExcelProcessThread() =>
            _excel.Close();

        /// <summary>
        /// Initializes ExcelDriver.
        /// </summary>
        /// <param name="filePath"></param>
        public ExcelHelper GetExcelProcessThread(string filePath)
        {
            _excel = ExcelReaderFactory.CreateOpenXmlReader
                (File.Open(filePath, FileMode.Open, FileAccess.Read));

            return this;
        }
    }
}