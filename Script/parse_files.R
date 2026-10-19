# load libraries ================================================================
library(striprtf)
library(stringr)

# converting one .rtf to txt file ============================================
convert_rtf_to_txt <- function(input_file, output_file) {
  rtf_text <- read_rtf(input_file)
  writeLines(rtf_text, output_file)
}

# convert all .rtf files in a directory =====================================
convert_all_rtf_in_directory <- function(input_directory, output_directory) {
  rtf_files <- list.files(input_directory, pattern = "\\.rtf$", full.names = TRUE, ignore.case = TRUE)
  
  if (!dir.exists(output_directory)) {
    dir.create(output_directory, recursive = TRUE)
  }
  
  for (rtf_file in rtf_files) {
    output_file <- file.path(output_directory, paste0(tools::file_path_sans_ext(basename(rtf_file)), ".txt"))
    convert_rtf_to_txt(rtf_file, output_file)
  }
}

## convert articles to .txt files ============================================
input_directory <- "data/rtf"
output_directory <- "data/txt"
convert_all_rtf_in_directory(input_directory, output_directory)

# extract elements headline, body, source, date, length from each article ==
extract_elements <- function(article_txt) {
  article_lines <- str_split_1(article_txt, "\\n")
  article_clean <- article_lines[!article_lines == ""]
  
  # remove whitespace from each line 
  article_clean <- trimws(article_clean)
  
  # remove empty lines again (lines with only whitespace become "" after trimws)
  article_clean <- article_clean[article_clean != ""]
  
  # headline, source and date are the first three lines
  headline <- article_clean[1]
  source <- article_clean[2]
  date <- article_clean[3]
  
  # body starts after the first "Body" line; if missing, after the date line
  body_index <- which(tolower(article_clean) == "body")[1]
  if (is.na(body_index)) {
    body_index <- 3
  }
  
  # body ends before the metadata block ("Classification" or "Load-Date:")
  end_markers <- c(which(article_clean == "Classification"), grep("^Load-Date:", article_clean))
  end_markers <- end_markers[end_markers > body_index]
  body_end_index <- if (length(end_markers) > 0) min(end_markers) - 1 else length(article_clean)
  
  # find length of the article
  length_index <- grep("^Length:", article_clean)
  length_value <- if (length(length_index) > 0) {
    article_clean[length_index[1]]
  } else {
    NA
  }
  
  # extract content of the article
  body <- if (body_end_index > body_index) article_clean[(body_index + 1):body_end_index] else character(0)
  
  return(list(headline = headline, body = body, source = source, date = date, length = length_value))
}


# parse single file ========================================================
parse_file <- function(file_name) {
  txt <- readLines(file_name)
  txt <- paste(txt, collapse = "\n")
  
  articles <- str_split_1(txt, "End of Document")
  
  # drop empty pieces (e.g. after the last "End of Document")
  articles <- articles[str_length(str_trim(articles)) > 0]
  
  parsed_articles <- lapply(articles, extract_elements)
  
  return(parsed_articles)
}

# parse all .txt files in a directory =======================================
parse_all_files_in_directory <- function(directory) {
  txt_files <- list.files(directory, pattern = "\\.txt$", full.names = TRUE)
  
  all_parsed_articles <- lapply(txt_files, parse_file)
  
  all_parsed_articles <- do.call(c, all_parsed_articles)
  
  return(all_parsed_articles)
}

directory <- "data/txt"
all_parsed_articles <- parse_all_files_in_directory(directory)

# convert to df and write to csv ============================================
articles_df <- do.call(rbind, lapply(all_parsed_articles, function(x) {
  data.frame(
    headline = x$headline,
    body = paste(x$body, collapse = " "),  # Concatenating all elements in the body
    source = x$source,
    date = x$date,
    length = x$length,
    stringsAsFactors = FALSE
  )
}))

# Write the data frame to a CSV file ========================================
write.csv(articles_df, file = "data/foodcrime_articles.csv", row.names = FALSE)
