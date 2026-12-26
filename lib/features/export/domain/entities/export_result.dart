class ExportResult {
  const ExportResult({
    this.spreadsheetId,
    this.spreadsheetUrl,
    this.fileName,
    this.filePath,
  });

  final String? spreadsheetId;
  final String? spreadsheetUrl;
  final String? fileName;
  final String? filePath;
}
