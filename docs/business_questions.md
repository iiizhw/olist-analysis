# Business Questions

1. 平台月度订单与 GMV 增长趋势如何？
（黑五峰值 +53.55%，首尾月残缺）→ notebooks/02_mart_analysis.ipynb
2. 平台真实用户复购率有多高？为什么低？
（3.00%，通过品类分析证伪单一耐用品假设，归因到聚合商业模式）→ 02_mart_analysis.ipynb & 09_sql_category_analysis.sql
3. 物流延迟对用户满意度影响有多大？
（7.99% 延迟订单拉动均分 4.29→2.57，1 星率暴涨 7 倍至 46.12%）→ 02_mart_analysis.ipynb
4. 哪些品类贡献了核心 GMV？
（Top 15 占 76.47%，美妆/手表/家居领跑）→ 09_sql_category_analysis.sql & 03_deep_dive_analysis.ipynb
5. 哪些人群和地区是最高 ROI 的运营抓手？
（RFM 50.36% 用户贡献 80.94% GMV；重点召回 At-Risk High-Value、重点优化第 2 大市场 RJ 的 13.29% 高延迟率）→ 10_sql_rfm_and_geo_analysis.sql & 03_deep_dive_analysis.ipynb

