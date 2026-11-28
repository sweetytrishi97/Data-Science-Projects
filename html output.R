# Install htmltools if not installed
if(!require(htmltools)) install.packages("htmltools")
library(htmltools)

# Sample top 10 global products (replace with your actual data)
top_products <- data.frame(
  Product_Name = c("Lipstick","Children's Book","Headphones","Hair Dryer","Perfume",
                   "Laptop","Tablet","Sneakers","Air Fryer","Jeans"),
  Product_Category = c("Beauty","Books","Electronics","Beauty","Beauty",
                       "Electronics","Electronics","Clothing","Home & Kitchen","Clothing"),
  Total_Sales = c(48159020,48145665,48044406,47428845,46284733,
                  46173868,46170022,46057296,45919708,45232819),
  Recommendation_Score = c(0.95,0.94,0.92,0.90,0.89,0.88,0.87,0.87,0.86,0.85)
)

# Function to create product card HTML
create_card <- function(name, category, sales, score) {
  htmltools::tags$div(
    style = "background-color:white; width:180px; border-radius:8px; 
             box-shadow:0 2px 5px rgba(0,0,0,0.2); padding:10px; margin:5px;
             text-align:center; display:inline-block;",
    tags$h4(name, style="color:#2E86C1; font-size:16px; margin:5px 0;"),
    tags$p(category, style="color:#555; margin:5px 0;"),
    tags$p(paste0("₹", format(sales, big.mark=",")), style="color:#333; margin:5px 0;"),
    tags$span(paste0("Score: ", score), 
              style="background-color:#2ECC71; color:white; padding:3px 6px; border-radius:4px; font-size:12px;")
  )
}

# Create all cards
cards <- lapply(1:nrow(top_products), function(i) {
  create_card(top_products$Product_Name[i],
              top_products$Product_Category[i],
              top_products$Total_Sales[i],
              top_products$Recommendation_Score[i])
})

# Build full HTML page
page <- htmltools::tags$html(
  htmltools::tags$head(
    htmltools::tags$title("Top 10 Recommended Products")
  ),
  htmltools::tags$body(
    htmltools::tags$h2("Top 10 Recommended Products", style="text-align:center; color:#C70039;"),
    htmltools::tags$div(
      style="display:flex; flex-wrap:wrap; justify-content:center;",
      cards
    )
  )
)

# Save to an HTML file
htmltools::save_html(page, "Top_10_Products.html")

# Open in browser automatically
browseURL("Top_10_Products.html")
dim()