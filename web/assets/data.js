window.dashboardData = {
  "summary": {
    "dataset_size": 500,
    "missing_shares_count": 25,
    "injected_outliers": [
      134,
      464
    ],
    "t_test": {
      "p_value": 0.3843,
      "reject_null": false,
      "mean_how_to": 1898.1899,
      "mean_news": 1769.5,
      "interpretation": "Fail to reject H0: no statistically significant engagement difference between How-to and News posts."
    },
    "anova": {
      "p_value": 0.4991,
      "reject_null": false,
      "interpretation": "Fail to reject H0: mean views are not significantly different across topics."
    },
    "regression": {
      "r_squared": 0.0353,
      "adj_r_squared": 0.0275,
      "interpretation": "Model R-squared is 0.035 (adjusted 0.028), showing the proportion of variance in views explained by word_count, has_image, publish_hour, and engagement_score."
    },
    "outliers": {
      "iqr_outlier_count": 26,
      "upper_bound": 25028.75,
      "top_1pct_threshold": 47563.83,
      "interpretation": "Top 1% view outliers were removed for a stability check; this supports practical planning without being overly influenced by rare viral posts."
    },
    "image_test": {
      "p_value": 0.1623,
      "interpretation": "The image effect is not statistically significant in this sample."
    },
    "memo_path": "assets/tables/business_memo.txt"
  },
  "topic_type_summary": [
    {
      "content_topic": "Finance",
      "content_type": "How-to",
      "mean_views": 13233.069,
      "mean_engagement_score": 2159.4828,
      "total_posts": 58
    },
    {
      "content_topic": "Finance",
      "content_type": "News",
      "mean_views": 22331.4348,
      "mean_engagement_score": 1970.4348,
      "total_posts": 46
    },
    {
      "content_topic": "Finance",
      "content_type": "Opinion",
      "mean_views": 11123.1818,
      "mean_engagement_score": 1904.7091,
      "total_posts": 55
    },
    {
      "content_topic": "Health",
      "content_type": "How-to",
      "mean_views": 11676.1053,
      "mean_engagement_score": 1886.6842,
      "total_posts": 57
    },
    {
      "content_topic": "Health",
      "content_type": "News",
      "mean_views": 10287.7231,
      "mean_engagement_score": 1677.7231,
      "total_posts": 65
    },
    {
      "content_topic": "Health",
      "content_type": "Opinion",
      "mean_views": 10750.78,
      "mean_engagement_score": 1790.18,
      "total_posts": 50
    },
    {
      "content_topic": "Tech",
      "content_type": "How-to",
      "mean_views": 10328.5312,
      "mean_engagement_score": 1671.6406,
      "total_posts": 64
    },
    {
      "content_topic": "Tech",
      "content_type": "News",
      "mean_views": 20404.1905,
      "mean_engagement_score": 1717.4762,
      "total_posts": 63
    },
    {
      "content_topic": "Tech",
      "content_type": "Opinion",
      "mean_views": 11223,
      "mean_engagement_score": 1737.881,
      "total_posts": 42
    }
  ],
  "outlier_comparison": [
    {
      "dataset": "With outliers",
      "content_topic": "Finance",
      "avg_views": 15135.4654
    },
    {
      "dataset": "Without top 1%",
      "content_topic": "Finance",
      "avg_views": 12066.7025
    },
    {
      "dataset": "With outliers",
      "content_topic": "Health",
      "avg_views": 10882.436
    },
    {
      "dataset": "Without top 1%",
      "content_topic": "Health",
      "avg_views": 10653.6784
    },
    {
      "dataset": "With outliers",
      "content_topic": "Tech",
      "avg_views": 14306.8402
    },
    {
      "dataset": "Without top 1%",
      "content_topic": "Tech",
      "avg_views": 10355.5542
    }
  ],
  "memo_text": "Date: 09 April 2026\n\nTo: Digital Content Manager\nFrom: Data Analytics Team\nSubject: Digital Content ROI Analyzer Findings\n\nDear Digital Content Manager,\n\nWe analyzed 500 blog posts to evaluate engagement and return potential across topics and formats. The How-to versus News t-test produced p-value = 0.3843, with average engagement scores of 1898.2 and 1769.5, respectively. This means there is no statistically significant difference between the two formats at the 5% significance level.\n\nOur topic-level ANOVA for views reported p-value = 0.4991, indicating no strong evidence of topic-level view differences. The image analysis (t-test on engagement by has_image) gave p-value = 0.1623. The image effect is not statistically significant in this sample. We recommend maintaining or increasing image usage, especially in high-value posts.\n\nOutlier review identified extreme viral posts that inflate average view metrics. For strategic planning, use both full-data and outlier-trimmed benchmarks; the trimmed view is more stable for routine forecasting, while viral-post tracking should remain a separate growth KPI.\n\nSincerely,\nMithun - Analyst\n"
};
