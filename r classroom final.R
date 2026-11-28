# =========================================
# ML BASED PRODUCT RECOMMENDATION SYSTEM
# Top 10 Products + Top 10 Customer-wise
# =========================================

library(dplyr)
library(readr)

# ---------- STEP 1: LOAD DATA ----------
file_path <- "C:/Users/sonika/Desktop/amazon_sales_2025_INR.csv"
data <- read_csv(file_path)

# ---------- STEP 2: DATA CLEANING ----------
data_clean <- data %>%
  filter(
    !is.na(Product_Name),
    !is.na(Product_Category),
    !is.na(Total_Sales_INR),
    !is.na(Review_Rating),
    !is.na(Quantity),
    !is.na(Customer_ID)
  ) %>%
  mutate(
    Quantity = as.numeric(Quantity),
    Total_Sales_INR = as.numeric(Total_Sales_INR),
    Review_Rating = as.numeric(Review_Rating)
  )

# ---------- STEP 3: PRODUCT LEVEL AGGREGATION ----------
product_summary <- data_clean %>%
  group_by(Product_Category, Product_Name) %>%
  summarise(
    total_quantity_sold = sum(Quantity),
    total_sales = sum(Total_Sales_INR),
    avg_rating = mean(Review_Rating),
    review_count = n(),
    .groups = "drop"
  )

# ---------- STEP 4: CREATE TRAINING LABEL ----------
normalize <- function(x) {
  (x - min(x)) / (max(x) - min(x))
}

product_train <- product_summary %>%
  mutate(
    recommendation_score =
      0.4 * normalize(total_sales) +
      0.3 * normalize(avg_rating) +
      0.2 * normalize(total_quantity_sold) +
      0.1 * normalize(review_count)
  )

# ---------- STEP 5: TRAIN ML MODEL ----------
rec_model <- lm(
  recommendation_score ~ total_sales + avg_rating +
    total_quantity_sold + review_count,
  data = product_train
)

# ---------- STEP 6: PREDICT USING MODEL ----------
product_train$predicted_score <- predict(rec_model, product_train)

# ---------- STEP 7: TOP 10 GLOBAL PRODUCT RECOMMENDATIONS ----------
top_10_products_ml <- product_train %>%
  arrange(desc(predicted_score)) %>%
  select(
    Product_Category,
    Product_Name,
    total_sales,
    avg_rating,
    total_quantity_sold,
    predicted_score
  ) %>%
  slice_head(n = 10)

print(top_10_products_ml)

# ---------- STEP 8: TOP 10 CUSTOMER-WISE RECOMMENDATIONS ----------
customer_top_10_ml <- data_clean %>%
  left_join(
    product_train %>%
      select(Product_Category, Product_Name, predicted_score),
    by = c("Product_Category", "Product_Name")
  ) %>%
  group_by(Customer_ID) %>%
  arrange(desc(predicted_score)) %>%
  slice_head(n = 10) %>%   # 🔹 TOP 10 PER CUSTOMER
  ungroup() %>%
  select(
    Customer_ID,
    Product_Name,
    Product_Category,
    predicted_score
  )

# Example: One customer
customer_top_10_ml %>%
  filter(Customer_ID == "CUST1001")

# ---------- STEP 9: SAVE OUTPUTS ----------
write.csv(top_10_products_ml,
          "C:/Users/sonika/Desktop/Top_10_Global_ML_Products.csv",
          row.names = FALSE)

write.csv(customer_top_10_ml,
          "C:/Users/sonika/Desktop/Top_10_Customer_Wise_ML_Recommendations.csv",
          row.names = FALSE)

cat("=== TOP 10 GLOBAL & CUSTOMER-WISE ML RECOMMENDATIONS GENERATED ===\n")
