# Run from the project folder with Rscript. See README.md.
# The first argument chooses the stage. The optional arguments let you keep
# practice draws in a separate folder or read a different saved workbook.
args <- commandArgs(trailingOnly = TRUE)
stage <- if (length(args)) args[[1L]] else "help"
folder <- if (length(args) >= 2L) args[[2L]] else "housing_sample"
workbook <- if (length(args) >= 3L) args[[3L]] else
  file.path("outputs", "housing_google_2026_11_10", "provo_housing_working_research.xlsx")
# Keep the seed fixed so the same inputs give the same draws.
seed <- 234L
property_target <- 20L

read_list <- function(name, required) {
  path <- file.path(folder, name)
  if (!file.exists(path)) stop("Missing ", path, call. = FALSE)
  # Read labels as text so a door labeled "01" stays "01".
  data <- read.csv(path, colClasses = "character", check.names = FALSE,
                   na.strings = "", fileEncoding = "UTF-8-BOM")
  if (!all(required %in% names(data))) {
    stop(name, " needs columns: ", paste(required, collapse = ", "), call. = FALSE)
  }
  data[] <- lapply(data, trimws)
  data
}

save_list <- function(data, name) {
  write.csv(data, file.path(folder, name), row.names = FALSE, na = "", fileEncoding = "UTF-8")
}

check_new <- function(names) {
  # Protect earlier draws and any inventory your team has already filled in.
  if (any(file.exists(file.path(folder, names)))) {
    stop("This stage already has output in ", folder,
         ". Use a new folder for a separate pilot or draw.", call. = FALSE)
  }
}

check_labels <- function(data, fields, name) {
  # Repeated choices would give the same building, floor, or door extra chances.
  labels <- data[fields]
  if (!nrow(labels) || anyNA(labels) || any(unlist(labels) == "") || anyDuplicated(labels)) {
    stop(name, " must have a unique, nonblank row for every eligible choice.", call. = FALSE)
  }
}

draw <- function(frame, target, level) {
  n <- nrow(frame)
  # If there are fewer choices than the target, include every eligible choice.
  k <- min(target, n)
  # Sample row positions so each eligible choice can be selected only once.
  selected <- frame[sample.int(n, k, replace = FALSE), , drop = FALSE]
  selected[[paste0(level, "_eligible")]] <- n
  selected[[paste0(level, "_selected")]] <- k
  # With equal chances within this list, each choice has probability k / n.
  selected[[paste0("p_", level)]] <- k / n
  selected
}

draw_children <- function(parents, inventory, parent_keys, child, target, stage_seed) {
  keys <- c(parent_keys, child)
  check_labels(inventory, keys, paste0(child, " inventory"))
  # Match every inventory row to its previously selected property, building,
  # or floor. Use all applicable IDs because labels can repeat across properties.
  parent_index <- vapply(seq_len(nrow(inventory)), function(i) {
    matches <- Reduce(`&`, lapply(parent_keys, function(key) parents[[key]] == inventory[[key]][i]))
    match(TRUE, matches, nomatch = 0L)
  }, integer(1))
  if (any(parent_index == 0L)) stop("Inventory includes an unselected parent.", call. = FALSE)
  # Stop if a selected location has no list yet, so it isn't silently skipped.
  missing <- setdiff(seq_len(nrow(parents)), parent_index)
  if (length(missing)) {
    labels <- apply(parents[missing, parent_keys, drop = FALSE], 1, paste, collapse = " / ")
    stop("Missing eligible choices for: ", paste(labels, collapse = ", "), call. = FALSE)
  }
  set.seed(stage_seed)
  do.call(rbind, lapply(seq_len(nrow(parents)), function(i) {
    # Draw separately within each selected location. Sorting keeps the draw
    # reproducible even if the same inventory rows are entered in another order.
    choices <- sort(inventory[[child]][parent_index == i], method = "radix")
    selected <- draw(setNames(data.frame(choices), child), target, child)
    cbind(parents[rep(i, nrow(selected)), , drop = FALSE], selected)
  }))
}

make_template <- function(selected, keys, next_key, name) {
  # Carry forward the IDs and leave a blank for the next real-world label.
  template <- selected[keys]
  template[[next_key]] <- ""
  save_list(template, name)
}

if (stage == "frame") {
  if (!requireNamespace("readxl", quietly = TRUE)) stop('Install readxl with install.packages("readxl").')
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  check_new("property_frame.csv")
  frame <- as.data.frame(readxl::read_excel(workbook, sheet = "provo_student_housing",
                                           col_types = "text"))
  # Accept corrected and legacy Excel headers. Use one name in all exported CSVs.
  address_headers <- intersect(c("street_address", "Address", "Adress"), names(frame))
  if (length(address_headers) != 1L) {
    stop("Expected one address column named Address, Adress, or street_address.")
  }
  names(frame)[names(frame) == address_headers[[1L]]] <- "street_address"
  required <- c("directory_number", "property_name", "street_address")
  if (!all(required %in% names(frame))) stop("Workbook is missing the property ID, name, or street address.")
  check_labels(frame, "directory_number", "Workbook property IDs")
  # Flag shared addresses for manual review. Sharing an address alone doesn't
  # establish that two listings represent the same sampling unit.
  address_key <- gsub("[^[:alnum:]]", "", tolower(frame$street_address))
  frame$shared_address <- !is.na(address_key) & nzchar(address_key) &
    (duplicated(address_key) | duplicated(address_key, fromLast = TRUE))
  frame$eligible <- "yes"
  frame$eligibility_note <- ""
  save_list(frame, "property_frame.csv")
  cat(nrow(frame), "properties copied. Review eligibility and shared addresses before drawing.\n")
} else if (stage == "properties") {
  check_new(c("selected_properties.csv", "building_inventory.csv"))
  frame <- read_list("property_frame.csv", c("directory_number", "property_name", "eligible", "eligibility_note"))
  check_labels(frame, "directory_number", "Property IDs")
  eligible <- tolower(frame$eligible)
  if (anyNA(eligible) || !all(eligible %in% c("yes", "no"))) stop("Use yes or no in the eligible column.")
  if (any(is.na(frame$eligibility_note[eligible == "no"]) | frame$eligibility_note[eligible == "no"] == "")) {
    stop("Record an eligibility note for every excluded property.")
  }
  # The eligibility review determines who enters the draw. Blank planning
  # counts do not disqualify a property.
  frame <- frame[eligible == "yes", , drop = FALSE]
  if (nrow(frame) < property_target) stop("There are fewer than ", property_target, " eligible properties.")
  frame <- frame[order(as.integer(frame$directory_number)), , drop = FALSE]
  set.seed(seed)
  selected <- draw(frame, property_target, "property")
  save_list(selected, "selected_properties.csv")
  make_template(selected, "directory_number", "building", "building_inventory.csv")
  cat("Selected", nrow(selected), "properties. Complete building_inventory.csv next.\n")
} else if (stage %in% c("buildings", "floors", "doors")) {
  # Each stage specifies its earlier selection file, inventory labels and limit.
  # The floor draw uses floor_inventory.csv, not the workbook's total_floors.
  settings <- switch(stage,
    buildings = list(parent = "properties", child = "building", keys = "directory_number",
                     target = 1L, seed_offset = 1L, next_key = "floor"),
    floors = list(parent = "buildings", child = "floor", keys = c("directory_number", "building"),
                  target = 2L, seed_offset = 2L, next_key = "door"),
    doors = list(parent = "floors", child = "door", keys = c("directory_number", "building", "floor"),
                 target = 3L, seed_offset = 3L, next_key = NULL))
  selected_name <- paste0("selected_", stage, ".csv")
  template_name <- if (!is.null(settings$next_key)) paste0(settings$next_key, "_inventory.csv")
  check_new(c(selected_name, template_name))
  parents <- read_list(paste0("selected_", settings$parent, ".csv"), settings$keys)
  check_labels(parents, settings$keys, "Previous selections")
  inventory <- read_list(paste0(settings$child, "_inventory.csv"), c(settings$keys, settings$child))
  selected <- draw_children(parents, inventory, settings$keys, settings$child,
                            settings$target, seed + settings$seed_offset)
  if (stage == "doors") {
    # A door must be reached through all four stages. Multiply the conditional
    # probabilities and invert the result for the door's design weight.
    # This weight is for apartment doors and does not adjust for nonresponse.
    selected$p_door_overall <- Reduce(`*`, lapply(
      c("p_property", "p_building", "p_floor", "p_door"), function(key) as.numeric(selected[[key]])))
    selected$door_design_weight <- 1 / selected$p_door_overall
    selected$visit_outcome <- ""
  }
  save_list(selected, selected_name)
  if (!is.null(template_name)) {
    make_template(selected, c(settings$keys, settings$child), settings$next_key, template_name)
  }
  cat("Selected", nrow(selected), stage, "and saved", selected_name, "\n")
} else {
  cat("Usage: Rscript sample_provo_housing.R frame|properties|buildings|floors|doors [output_folder] [workbook]\n")
}
