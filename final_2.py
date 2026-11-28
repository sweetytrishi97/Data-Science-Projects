# -*- coding: utf-8 -*-
"""
Created on Sat Dec 27 14:30:58 2025

@author: sonika
"""
import pandas as pd
import matplotlib.pyplot as plt

# ==============================
# LOAD DATA
# ==============================
file_path = "cleaned_data_powerbi.csv"   # keep csv in same folder
df = pd.read_csv(file_path)
df.columns = df.columns.str.strip()

# Ensure numeric
numeric_cols = ['Mrp', 'Price', 'Quantity', 'Unit_Price_INR', 'Total_Sales_INR']
for col in numeric_cols:
    df[col] = pd.to_numeric(df[col], errors='coerce').fillna(0)

# Calculations
total = df[numeric_cols].sum()
average = df[numeric_cols].mean()

top_products = df.groupby('Product_Name')['Total_Sales_INR'].sum().sort_values(ascending=False).head(10)
category_sales = df.groupby('Product_Category')['Total_Sales_INR'].sum().sort_values(ascending=False)
brand_price = df.groupby('Brand')['Unit_Price_INR'].mean().sort_values(ascending=False).head(10)

# ==============================
# SINGLE DASHBOARD (3 x 2)
# ==============================
fig, axs = plt.subplots(3, 2, figsize=(20,18))
fig.suptitle("Product Sales Data Analysis Dashboard", fontsize=24, fontweight='bold')

# 1️⃣ Total Values
axs[0,0].bar(total.index, total.values, color='skyblue')
axs[0,0].set_title("Total Values by Column", fontsize=14)
axs[0,0].tick_params(axis='x', rotation=45)
axs[0,0].grid(axis='y', linestyle='--', alpha=0.6)

# 2️⃣ Average Values
axs[0,1].bar(average.index, average.values, color='orange')
axs[0,1].set_title("Average Values by Column", fontsize=14)
axs[0,1].tick_params(axis='x', rotation=45)
axs[0,1].grid(axis='y', linestyle='--', alpha=0.6)

# 3️⃣ Trend Analysis
axs[1,0].plot(df.index, df['Quantity'], label='Quantity', color='red')
axs[1,0].plot(df.index, df['Total_Sales_INR'], label='Total Sales', color='green')
axs[1,0].set_title("Trend Analysis: Quantity vs Total Sales", fontsize=14)
axs[1,0].legend()
axs[1,0].grid(True, linestyle='--', alpha=0.6)

# 4️⃣ Top 10 Products
axs[1,1].barh(top_products.index[::-1], top_products.values[::-1], color='teal')
axs[1,1].set_title("Top 10 Products by Sales", fontsize=14)
axs[1,1].grid(axis='x', linestyle='--', alpha=0.6)

# 5️⃣ Category-wise Sales
axs[2,0].bar(category_sales.index, category_sales.values, color='coral')
axs[2,0].set_title("Category-wise Total Sales", fontsize=14)
axs[2,0].tick_params(axis='x', rotation=45)
axs[2,0].grid(axis='y', linestyle='--', alpha=0.6)

# 6️⃣ Brand-wise Avg Price
axs[2,1].barh(brand_price.index[::-1], brand_price.values[::-1], color='purple')
axs[2,1].set_title("Top 10 Brands by Avg Unit Price", fontsize=14)
axs[2,1].grid(axis='x', linestyle='--', alpha=0.6)

plt.tight_layout(rect=[0,0,1,0.96])
plt.show()
