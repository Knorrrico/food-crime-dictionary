# Food Fraud in the News: Building a Dictionary

How do you find news about food fraud in a sea of articles? This pilot study builds a
topic-specific dictionary from newspaper coverage, using keyness, word pairs and topic models in R.
It laid the groundwork for a larger study of
[corporate crime in the food industry](https://github.com/Knorrrico/food-industry-crime-media).

![R](https://img.shields.io/badge/R-quanteda%20%7C%20seededlda-276DC3?logo=r&logoColor=white)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

Existing food fraud databases such as RASFF or MediSys-FF miss categories and offer few filters.
Newspapers fill the gap where official sources are thin, but only if you can pull the right
articles out of the stream.

## Findings

| | |
|---|---:|
| Seed keywords | 28 |
| Newspaper articles (LexisNexis, Sep 2022 – Jul 2024) | 3,235 |
| Dictionary after text mining | 92 terms |

- **The approach works.** Keyness against a reference corpus of 58,000 general news articles brings
  up *fraud*, *adulteration* and *contamination* among the top terms, and word pairs and context
  windows more than triple the dictionary.
- **India dominates the coverage.** Indian and Pakistani papers publish the most on food crime, in
  part because food security is a central political topic there. A Latin American news aggregator
  alone supplies about 20 % of all articles.
- **Anomalies point to stories.** One unusual keyword, *pettovello*, led to a cluster of names from
  Argentina: the food scandal around minister Sandra Pettovello, accused of holding back 7,900 tonnes
  of food meant for soup kitchens.
- **Ten topics, not all criminal.** An LDA model (k = 10) finds six thematic topics, such as food
  hygiene and inspection or post-Brexit trade, and three regional ones. For criminological use, the
  topics need sharper, theory-driven seeds.

<p align="center">
  <img src="figures/articles_by_country.png" width="75%" alt="World map of article counts per country, with India highest">
</p>
<p align="center"><sub>Articles per country of publication. Countries were assigned by GPT-4 and
checked by hand for the largest outlets.</sub></p>

## How it works

```mermaid
flowchart LR
    A[GPT-4 seed keywords] --> B[LexisNexis<br/>RTF exports]
    B --> C[parse_files.R]
    C --> D[preprocessing_csv.R<br/>corpus + reference]
    D --> E[descriptive_analysis.R<br/>sources, time, map]
    D --> F[text_mining.R<br/>keyness, bigrams, LDA]
    F --> G[dictionary]
```

1. **Collect.** 28 seed keywords, generated with GPT-4, return English-language newspaper articles.
2. **Parse.** RTF exports are converted to text and split into headline, source, date and body.
3. **Mine.** Keyness against the Kaggle *Global News Dataset*, a bigram network, keyness in a
   ten-word window around key terms, and an LDA whose k is chosen by perplexity and divergence.

The seed keywords and the outlet-to-country table are in [`data/`](data/).

## Run it

Put the LexisNexis exports in `data/rtf/` and the reference corpus in `data/reference.csv`, open
`FoodCrime.Rproj` and run `source("Script/main.R")`. Set `RUN_PARSING <- TRUE` for the first run.

```r
install.packages(c("tidyverse", "striprtf", "quanteda", "quanteda.textstats", "quanteda.textplots",
                   "quanteda.textmodels", "lexicon", "seededlda", "LDAvis", "igraph", "ggraph",
                   "sf", "rnaturalearth", "rnaturalearthdata", "countrycode", "viridis"))
```

The articles are licensed through LexisNexis and not included.

## Known issues

- The code was corrected in October 2026: article bodies no longer include database metadata,
  duplicates are removed, and topic coherence follows the standard definition. Numbers can differ
  slightly from the original write-up.
- The search window and the database's indexing dates do not match: the corpus also holds articles
  from 2020.

## License

Code under [MIT](LICENSE). News articles are not part of this repository.
