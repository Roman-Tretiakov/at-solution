using AT_Menora.Core.Constants;
using AT_Menora.HelperProject.Context;
using System.Diagnostics;
using System.Text.RegularExpressions;

namespace AT_Menora.HelperProject
{
    public static class FileHelper
    {
        /// <summary>
        /// Gets path to downloaded file.
        /// </summary>
        /// <returns></returns>
        public static string GetPathToDownloadedFile() =>
            Path.Combine(FeatureDictionary.Get<string>("folderPath"), FeatureDictionary.Get<string>("currentFile"));

        public static string GetPathToDocumentForUpload(string documentName)
        {
            var pathToSolution = GetPathToSolutionRoot();
            var docs = Directory.GetFiles(Path.Combine(pathToSolution, Constants.NameFolderForUpload), documentName);
            return docs[0];
        }

        /// <summary>
        /// Rename file by number increment on end of file name. If file doesn't have any number on the end zero will be added to the end.
        /// </summary>
        /// <param name="filePath">Full path to file to be renamed including extension</param>
        public static void RenameFileWithIncrementNumber(string filePath)
        {
            try
            {
                // Получаем директорию и имя файла
                string directory = Path.GetDirectoryName(filePath);
                string fileName = Path.GetFileNameWithoutExtension(filePath); // Имя файла без расширения
                string extension = Path.GetExtension(filePath); // Расширение файла
                var newNumber = 0;
                string newFileName, newFilePath = null;
               
                // Используем регулярное выражение для поиска числа в конце имени файла
                var match = Regex.Match(fileName, @"(\d+)$");
                
                if (match.Success)
                {
                    // Увеличиваем число на 1
                    newNumber = int.Parse(match.Value) + 1;

                    // Формируем новое имя файла
                    newFileName = Regex.Replace(fileName, @"\d+$", newNumber.ToString()); // Заменяем число на новое
                }
                else
                {
                    Logger.Warning("Не удалось найти число в конце имени файла. Был добавлен 0");
                    newFileName = fileName + newNumber.ToString();
                }

                newFilePath = Path.Combine(directory, newFileName + extension);
                
                // Переименовываем файл
                File.Move(filePath, newFilePath);
                Console.WriteLine($"Файл успешно переименован: {newFilePath}");
            }
            catch (Exception ex)
            {
                Logger.Error("Ошибка при переименовании файла: " + ex.Message);
            }
        }

        /// <summary>
        /// Gets path to solution root.
        /// </summary>
        /// <returns></returns>
        public static string GetPathToSolutionRoot()
        {
            var directoryPath = AppDomain.CurrentDomain.BaseDirectory;

            while (!Directory.GetFiles(directoryPath, "*.sln", SearchOption.TopDirectoryOnly).Any())
                directoryPath = Path.GetFullPath(Path.Combine(directoryPath, ".."));

            return directoryPath;
        }

        /// <summary>
        /// Removes all content from file.
        /// </summary>
        /// <param name="filePath"></param>
        public static void CleanFile(string filePath) =>
            File.WriteAllText(filePath, string.Empty);

        /// <summary>
        /// Adds file text to the end of file.
        /// </summary>
        /// <param name="filePath"></param>
        /// <param name="fileText"></param>
        public static void WritingFile(string filePath, string fileText)
        {
            using var fstream = new FileStream(filePath, FileMode.OpenOrCreate);
            var array = System.Text.Encoding.Default.GetBytes(fileText);
            fstream.Write(array, 0, array.Length);
        }

        /// <summary>
        /// Gets all file lines as list.
        /// </summary>
        /// <param name="filePath"></param>
        /// <returns></returns>
        public static List<string> ReadingFile(string filePath) =>
            File.ReadAllLines(filePath).ToList();

        /// <summary>
        /// Checks if the file exists by file name.
        /// Folder with downloaded files - Sources/DownloadedFiles.
        /// </summary>
        /// <param name="fileName">The file name can be full or partial.</param>
        /// <param name="timeWaiting">Waiting time until file present.</param>
        /// <returns></returns>
        public static bool DoesDownloadedFileExistWithWaiting(string fileName, int timeWaiting = 30)
        {
            var globalSw = Stopwatch.StartNew();

            while (globalSw.Elapsed.TotalSeconds <= timeWaiting)
            {
                if (DoesDownloadedFileExist(fileName))
                    return true;

                Thread.Sleep(250);
            }

            return false;
        }

        /// <summary>
        /// Checks is any file downloaded.
        /// </summary>
        /// <returns></returns>
        public static bool IsAnyFileDownloaded() =>
            !FeatureDictionary.Get<int>("numberOfFilesBeforeTestRun")
                .Equals(Directory.GetFiles(FeatureDictionary.Current["folderPath"].ToString()).Length);

        /// <summary>
        /// Checks if a any new file exists after the stream has downloaded all the files.
        /// </summary>
        /// <param name="timeWaiting"></param>
        /// <returns></returns>
        public static bool IsFileDownloaded(int timeWaiting = 60)
        {
            var result = false;
            WaitThreadFinishedLoading(timeWaiting);

            if (IsThreadFinishedLoading())
                result = File.Exists(GetPathToDownloadedFile());

            return result;
        }

        /// <summary>
        /// Checks if the file with the specified name appears.
        /// </summary>
        /// <param name="fileName">File name can be full or partial.</param>
        /// <returns></returns>
        private static bool DoesDownloadedFileExist(string fileName)
        {
            var path = FeatureDictionary.Current["folderPath"].ToString();

            foreach (var file in Directory.GetFiles(path))
            {
                var currentFile = new FileInfo(file);

                if (currentFile.Name.Contains(fileName))
                {
                    if (DateTime.Now.EqualsDateTime(currentFile.LastWriteTime, 60))
                    {
                        Logger.Step($"File '{currentFile.Name}' exists.");
                        FeatureDictionary.Current["currentFile"] = currentFile.Name;
                    }
                    else
                        Logger.Step($"File exist, but has been download too long. " +
                                    $"Creation time is {currentFile.CreationTime}. Data time now is {DateTime.Now}.");

                    return true;
                }
            }

            return false;
        }

        /// <summary>
        /// Waits for thread downloads to complete over some time.
        /// </summary>
        /// <param name="timeWaiting"></param>
        private static void WaitThreadFinishedLoading(int timeWaiting = 60)
        {
            var globalSw = Stopwatch.StartNew();
            while (globalSw.Elapsed.TotalSeconds <= timeWaiting)
                if (IsThreadFinishedLoading())
                    break;
        }

        /// <summary>
        /// Checks if the thread has finished all downloads.
        /// </summary>
        /// <returns></returns>
        private static bool IsThreadFinishedLoading()
        {
            var path = FeatureDictionary.Current["folderPath"].ToString();

            double oldFolderSize = Directory.GetFiles(path, "*", SearchOption.AllDirectories).Sum(t => new FileInfo(t).Length);
            Thread.Sleep(1000);
            double newFolderSize = Directory.GetFiles(path, "*", SearchOption.AllDirectories).Sum(t => new FileInfo(t).Length);

            if (!oldFolderSize.Equals(newFolderSize))
                return false;

            Logger.Step("The thread has finished loading.");

            return true;
        }
    }
}