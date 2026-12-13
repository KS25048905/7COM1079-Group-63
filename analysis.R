# 7COM1079 Group 63 - DS357 hospital services analysis
# Run from the project folder; CSV files are expected in data/
library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)

# 1. Import ------------------------------------------------------------
weekly <- read_csv("data/services_weekly.csv", show_col_types = FALSE)

# 2. Checks and cleaning -----------------------------------------------
print(dim(weekly))
print(names(weekly))
print(colSums(is.na(weekly)))
print(sum(duplicated(weekly)))
stopifnot(all(weekly$patients_admitted + weekly$patients_refused ==
                weekly$patients_request))
# Every week needs at least one request (avoids dividing by zero)
stopifnot(all(weekly$patients_request > 0))
# Each service should have exactly 52 weekly rows
stopifnot(all(table(weekly$service) == 52))

study <- weekly %>%
  filter(service %in% c("emergency", "surgery")) %>%
  mutate(service = factor(service, levels = c("emergency", "surgery")),
         refusal_rate = patients_refused / patients_request)

# 3. Summary -------------------------------------------------------------
totals <- study %>%
  group_by(service) %>%
  summarise(requests = sum(patients_request),
            admitted = sum(patients_admitted),
            refused  = sum(patients_refused),
            prop_refused = refused / requests, .groups = "drop")
print(as.data.frame(totals))

# 4. Two-proportion test (Base R) ----------------------------------------
test <- prop.test(x = totals$refused, n = totals$requests, correct = FALSE)
print(test)
tab <- as.matrix(totals[, c("refused", "admitted")])
rownames(tab) <- totals$service
print(chisq.test(tab, correct = FALSE)$expected)

# Contingency table with totals, saved for the report
contingency <- addmargins(as.table(tab))
print(contingency)
dir.create("results", showWarnings = FALSE)
write.csv(as.data.frame.matrix(contingency), "results/contingency_table.csv")
h <- 2 * asin(sqrt(totals$prop_refused[1])) - 2 * asin(sqrt(totals$prop_refused[2]))
cat("Cohen's h:", h, "\n")

# Sensitivity check: weekly rates, because patients are clustered in weeks
print(tapply(study$refusal_rate, study$service, median))
print(wilcox.test(refusal_rate ~ service, data = study, exact = FALSE))

# 5. Graphs ----------------------------------------------------------------
dir.create("figures", showWarnings = FALSE)

long <- totals %>%
  select(service, admitted, refused) %>%
  pivot_longer(c(admitted, refused), names_to = "outcome", values_to = "n") %>%
  group_by(service) %>%
  mutate(prop = n / sum(n))

p1 <- ggplot(long, aes(service, prop, fill = outcome)) +
  geom_col() +
  geom_text(aes(label = sprintf("%.1f%%", 100 * prop)),
            position = position_stack(vjust = 0.5), colour = "white") +
  scale_fill_manual(values = c(admitted = "#2b6c8f", refused = "#b4472e")) +
  labs(title = "Outcome of admission requests by service",
       x = "Service", y = "Proportion of requests", fill = "Outcome") +
  theme_minimal()
ggsave("figures/fig1_proportions.png", p1, width = 6, height = 4, dpi = 200, bg = "white")

p2 <- ggplot(study, aes(refusal_rate)) +
  geom_histogram(binwidth = 0.1, boundary = 0, fill = "#2b6c8f", colour = "white") +
  facet_wrap(~service, ncol = 1) +
  labs(title = "Distribution of weekly refusal rates",
       x = "Weekly proportion of requests refused", y = "Number of weeks") +
  theme_minimal()
ggsave("figures/fig2_weekly_hist.png", p2, width = 6, height = 4.5, dpi = 200, bg = "white")
