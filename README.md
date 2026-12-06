## Summary

The objective for this project was to determine what type of customer was likely to return based on the information about purchases provided, in order to make an educated decision about how to spend the store's marketing budget. While analyzing specifically whether or not someone returned proved to be a flawed concept with the given data, I still managed to come up with a budget assignment based on groups determined by principal component analysis and k-means clustering, with budgets and reasoning as follows:

| Segment | Customers | Predicted return rate | Marketing action | Allocation | Percent of budget | Justification
|:--------------|--------------:|--------------:|--------------:|--------------:|--------------:|--------------:|
| Segment 1 | High spenders | 1 | Short, low-cost reminders | $200k | 20% | Maintain loyal customers |
| Segment 2 | Medium spenders| 1 | Targeted advertisements of higher-priced products | $600k | 60% | Highest growth potential |
| Segment 3 | Low spenders | 1 | None | $0 | 0% | Unlikely to see returns on investment |
| Segment 4 | Low but recent spenders | 1 | Sales and promotionals to capture shopping over competition | $200k | 20% | Attempt to capture new spending into loyal customers |

## Customer-level Feature Creation
The first step in the process was to construct a table that contained information about each potential customer. Since I want to use demographic information for the logistic regression, I decided to only calculate the data about customers with demographic information available (more about the impact of this choice later.) Because of this, I simply added the calculated information directly to the demographics table. The information I ended up using for was recency, frequency, total spent, product diversity, and category count. Average spent per basket was calculated but unused, as it is completely dependent on total spent and frequency.

## Principle Component Analysis
Principle component Analysis was run on these five data points, which returned the following weights:

| Data Point | PC1 | PC2 | PC3 | PC4 | PC5 |
|:--------------|--------------:|--------------:|--------------:|--------------:|--------------:|
| Recency | -0.218 | -0.975 | 0.038 | -0.013 | -0.008 |
| Frequency | 0.477 | -0.084 | 0.726 | 0.471 | -0.129 |
| Total Spent | 0.475 | -0.140 | -0.682 | 0.538 | -0.026 |
| Product Diversity | 0.503 | -0.112 | 0.042 | -0.383 | 0.766 |
| Category Count | 0.497 | -0.101 | -0.071 | -0.584 | -0.630 |

Each principle component had the following importance:

| Metric | PC1 | PC2 | PC3 | PC4 | PC5 |
|:--------------|--------------:|--------------:|--------------:|--------------:|--------------:|
| Standard Deviation | 1.9420 | 0.9290 | 0.44352 | 0.3795 | 0.15833 |
| Proportion of Variance | 0.7542 | 0.1726 | 0.03934 | 0.0288 | 0.00501 |
| Cumulative Proportion | 0.7542 | 0.9268 | 0.96619 | 0.9950  | 1.00000 |

PC1 represents how much of a shopper the person is. Frequency, total spent, product diversity, and category count are all highly correlated, and PC1 captures this correlation. The higher PC1 is, the more the person shops. There is also a slight negative correlation with recency, since the more often a person shops, the fewer days it likely has been since the last time they shopped. PC2 is mostly just a sliding scale of recency, with a large -0.975 weight. There is also a very small weight for each of the other four data points in PC2, but the weights for all four add up to less than half the weight for recency. They are again also mostly the same, since they have such a strong correlation.

Because the cumulative proportion of PC1 and PC2 is 0.9268, PC3 through PC5 will not be considered in further analysis.

## K-means Clustering
In order to determine how to group people into defined clusters, I used k-means clustering in principle component space. The first step is to determine the proper number of groups that exist. 

In the elbow method, what is being measured is the total distance squared between every person and the center of their group. Lower is better, but increasing k is always going to lead to a reduced distance, so what I'm looking for is a k where going from k - 1 to k led to a significant decrease, but going from k to k + 1 does not lead to a significant decrease. Plotting k against the total sum, this should look like a bent elbow, hence the name "elbow method." Notable elbows occur at k = 2 and k = 4.
![](kmeans_elbow.png)

In the silhouette method, what is being measured is the size of the gaps between groups. Higher is better here, but higher k will always trend downwards (though unlike elbow method, k will not necessarily be lower than k - 1). So the balance here is finding a balance between high k and high silhouette. Fortunately, for this data set, k = 4 is an obvious choice, since the difference in silhouette between k = 2 and k = 4 is miniscule, and there is a sharp drop-off after k = 4.
![](kmeans_silhouette.png)

Since k = 4 is a solid candidate for both elbow and silhouette methods, it is what I will choose as the proper number of groups for the k-means clustering.

## Describing Clusters

![](kmeans_cluster.png)
In interpreting this graph, it is important to remember that PC1 represents generally whether someone purchases a lot with higher representing more, and PC2 represents generally how recently someone purchased something, with higher numbers meaning more recently. So, the four groups can be broken down as follows:

| Cluster Number | Color | Group description | 
|:--------------|:--------------|:--------------|
| 1 | Red | High spenders. The people in this group have the highest PC1, so they are already purchasing the most. |
| 2 | Green | Medium spenders. The people in this group have a lower PC1 than group 1, indicating lower overall spending, but roughly the same PC2. |
| 3 | Blue | Low, non-recent spenders. The people in this group have an extremely low PC1 and PC2, which means they have not bought very much and it was not very recent. |
| 4 | Purple | Low, recent spenders. The people in this group have a low PC1 but a high PC2. This means they have not bought very much, but it was relatively recent. |

## Flaws with this analysis

While some information was able to be gleaned about spending patterns from this analysis, there are glaring issues that cannot be ignored.

### The demographic information is difficult to utilize
At the beginning of my analysis, I made the decision to use only the shopping data of people I have the demographic analysis of. The motivation behind this decision was the desire to use this information in logistic regression; if I have some people where some fields were blank, I would not be able to use information about a households income, for instance, to determine if they were more likely to return. However, when using this subset of the data, only 2% of people were marked as 0 in the "returned" field. This is not nearly high enough to do a logistical regression, since the most accurate model would simply be the one that assumes everyone returns. (This is why the "predicted return rate" in the summary table is exactly one for every group.) Additionally, the full data set has a 14% retention rate, which implies that the subset of people who gave their demographic information is not at all random. However, attempting to use the full data set did not allow me to use the demographic data either, since it only existed for a ceratin subset of the group (an attempt at circumventing this can be seen in the "old" file in the project.) Either scenario results in not using the demographic data, despite its obvious importance.

### The retained method is fundamentally flawed
The method of determining whether someone became a more loyal customer fails for a number of reasons. First of all, definitions of the periods is completely arbitrary. If someone shops twice, two months apart, they would be considered "retained" if their first purchase was in August and their second in October, but not if their first purchase was in July and their second in September. A better approach would be to analyse the return time of shoppers individually. Did they make another purchase within a certain amount of time from their first? Second, the holdout period includes the Christmas season, which is when an abnormally large number of people go shopping.
