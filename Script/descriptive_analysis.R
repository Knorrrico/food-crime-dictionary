# load libraries
library(dplyr)
library(ggplot2)
library(lubridate)
library(sf)
library(rnaturalearth)
library(rnaturalearthdata)
library(countrycode)
library(viridis)

# aggregate by source and count the number of articles =========================
source_aggregation <- data_food |> 
  group_by(source) |> 
  summarise(article_count = n()) |> 
  arrange(desc(article_count))

# top n sources by number of articles
top_n_sources <- source_aggregation |> 
  slice_max(article_count, n = 10)

# plot bar chart of top n sources
ggplot(top_n_sources, aes(x = reorder(source, -article_count), y = article_count)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  labs(title = "Top 10 Sources by Number of Articles", x = "Source", y = "Number of Articles") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# month and year columns
data_food <- data_food |> 
  mutate(month = month(date, label = TRUE),  
         year = factor(year(date)))  

# group by year and month
heatmap_data <- data_food |> 
  group_by(year, month) |> 
  summarise(article_count = n(), .groups = "drop")

# plot heatmap, x is month, y is year, fill is count
ggplot(heatmap_data, aes(x = month, y = year, fill = article_count)) +
  geom_tile(color = "white") +
  scale_fill_viridis_c(option = "C") +  
  labs(title = "Article Frequency Heatmap", x = "Month", y = "Year", fill = "Number of Articles") +
  theme_minimal()

# country mapping =============================================================
country_article_counts <- data_food |> 
  group_by(Country) |> 
  summarise(article_count = n()) 

# load world map data
world <- ne_countries(scale = "medium", returnclass = "sf")

# match countries by ISO code, not by name ("United States" vs. "United States of America")
country_article_counts <- country_article_counts |> 
  filter(!is.na(Country), Country != "Other") |> 
  mutate(iso3 = countrycode(Country, origin = "country.name", destination = "iso3c"))

# merge article counts with world map data (adm0_a3 is also set where iso_a3 is "-99")
world_with_data <- world |> 
  left_join(country_article_counts, by = c("adm0_a3" = "iso3"))

# plot world map with article counts
ggplot(world_with_data) +
  geom_sf(aes(fill = article_count), color = "white") +
  scale_fill_gradientn(colors = c("lightblue", "yellow", "orange", "red", "darkred"), 
                       na.value = "gray80", name = "Number of Articles") +  # Custom legend title
  theme_minimal() +
  labs(title = "World Map of Article Counts per Country", x = "", y = "") +
  theme(panel.grid = element_blank(), axis.text = element_blank(), axis.ticks = element_blank())

