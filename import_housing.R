# Run from the extracted data folder, or set data_dir to that folder.
data_dir <- "."
housing <- read.csv(file.path(data_dir, "provo_student_housing.csv"),
                    colClasses = "character", na.strings = "",
                    fileEncoding = "UTF-8", check.names = FALSE)
housing$directory_number <- as.integer(housing$directory_number)
housing$research_date <- as.Date(housing$research_date, format = "%Y-%m-%d")
stopifnot(nrow(housing) == 173L, anyDuplicated(housing$listing_id) == 0L)
print(table(housing$evidence_status))
# Optional: keep these separate from the main inventory.
older_leads <- read.csv(file.path(data_dir, "older_unverified_leads.csv"),
                        colClasses = "character", na.strings = "",
                        fileEncoding = "UTF-8", check.names = FALSE)
