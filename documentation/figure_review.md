# Figure review

_Review of the six saved images, read at the size they have in a 6.5 inch report column. Each problem has a number. The review describes the figures as they were; problems marked **Fixed** were corrected on 2026-12-20, and the images in `documentation/figure_review_images/` show the old and new versions side by side. Those images were made once for this review and are not rebuilt by any script._

Problems are listed most serious first. n is the number of requests. Numbers come from the figures' summary tables in `output/tables` or from the processed data.

## Course standards

| Standard | Heat map | 3 | 8 | 9 | 11 | 12 |
|---|---|---|---|---|---|---|
| Title states the finding | **No** | Yes | Yes | Yes | Yes | Yes |
| Axes in plain words, with units | Yes | Yes | Yes | Yes | Yes | Yes |
| White background, light gridlines | Yes | Yes | Yes | Yes | Yes | Yes |
| Color consistent and safe for color-vision deficiency | Yes | Yes | Yes | Yes | One gray | Yes |
| Caption with source and number of rows | Yes | Yes | Yes | Yes | Yes | Yes |
| Text readable at 6.5 inches | **No** (4 to 6 point) | Yes | Mostly | Yes | Yes | Yes |

The captions of the five numbered figures are about 8 point: readable in the report, too small to rely on in a slide.

## Correlation heat map (`eda_correlation_heatmap`)

1. **Axes:** the same 12 variables run down and across, which suits a correlation matrix. Their order is not meaningful: related variables are not side by side.
2. **Color, size, shape:** color shows the correlation, blue below zero and red above. Size and shape are not used, and the printed numbers help.
3. **Panels or overlay:** one panel is right, because it is one matrix.
4. **Variable types:** a correlation is a number with a meaningful middle, so two colors meeting at gray suit it. Six of the 12 variables are 0/1, and the labels say so.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| H.1 | The text is 4 to 6 point in the report column | Cannot read the variable names or numbers | **Fixed:** redrawn 6.5 inches wide with short names. Numbers are 8 point and names 9 point. |
| H.2 | The darkest cells are true by definition: the diagonal, and two versions of days to close (1.00) | Takes these for the strongest findings, and passes over the 0.2 to 0.3 values | **Fixed:** the diagonal is gone, and the 8 pairs linked by definition are white with an outline. |
| H.3 | The title names the topic, not a finding | Does not know what to look for | **Fixed:** the title now states the strongest correlations with being open more than 30 days. |
| H.4 | Every value appears twice, above and below the diagonal | Reads 144 cells to learn 66 values | **Fixed:** each pair is shown once. |
| H.5 | Request type is missing, because it is a category, and all types are pooled | Misses the biggest divider in the data, and may read 0.24 for same-type backlog as holding within each type | **Fixed:** the caption says all three request types are combined. |

**Different chart form?** Yes, if the point is what goes with waiting longer. Sorted bars of each variable's correlation with days to close would show that at a glance. The matrix is better for checking all pairs. The figure was first left as it was, then redrawn on 2026-12-20.

## Figure 3: days to close by request type

1. **Axes:** the outcome (days) is vertical and the category is horizontal, ordered from slowest to fastest. This is the standard layout.
2. **Color, size, shape:** color repeats the request type. It adds no new variable, but keeps each type's color the same across figures. Size and shape are not used.
3. **Panels or overlay:** one panel is right, because the types must be compared on one scale.
4. **Variable types:** a number on a continuous scale and a category as separate boxes. The share over 30 days is a 0/1 variable and appears only as text.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| 3.1 | The log scale shrinks the gap | Sees streetlights as a few times slower than potholes, when the medians are 74 times apart (370 and 5 days) | Say in the axis title or caption that equal steps multiply the days |
| 3.2 | "Took a median of 370 days to close" includes 3,776 streetlight requests (44% of 8,493) that are still open; only the caption hints at it | Thinks all of them were closed | **Fixed:** the share still open is now written above each box. The title is unchanged. |
| 3.3 | Graffiti combines three services with medians of 0 (Public), 21 (Private) and 46 days (Code Enforcement) | Believes graffiti is fast everywhere | Note it in the caption, or show the three |
| 3.4 | The share over 30 days is text only, although it is half of the title | Compares the boxes and passes over 86%, 16% and 19% | Add a small bar panel of the shares |
| 3.5 | The 866 streetlight points sit on top of each other and look like about 12 | Thinks very fast streetlight requests are rarer than they are (10%) | Spread the points out, or state the count |

**Different chart form?** The box plot is the best choice for showing the spread. For the title's comparison alone, bars of the share over 30 days would be quicker to read, because they need no log scale.

## Figure 8: slowest communities for each request type

1. **Axes:** communities are vertical and the outcome is horizontal. This reverses the usual layout, with good reason: the names are long. Each panel is sorted from slowest.
2. **Color, size, shape:** color repeats the panel. Size shows the number of requests, a number, which suits it. Shape is not used.
3. **Panels or overlay:** panels are right. The communities differ by type, and the medians run from 3 to 672 days.
4. **Variable types:** all suit their mapping.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| 8.1 | Each panel has its own scale | Sees Clairemont Mesa graffiti (5 days) as being as slow as Black Mountain Ranch streetlights (672 days) | Put the unit and range in each panel heading |
| 8.2 | The median hides the long waits | Takes San Ysidro as the worst for potholes; its median is higher than La Jolla's (13 and 11 days), but 14.9% of its requests (25 of 168) were open over 30 days against 36.1% in La Jolla (433 of 1,201) | Write the share over 30 days beside each dot |
| 8.3 | Some ranks rest on few requests: Sabre Springs 30, Carmel Mountain Ranch 35, Barrio Logan 36 | Trusts every rank equally | Write n beside each name, or raise the minimum |
| 8.4 | Ties look like ranks: six communities share a graffiti median of 3 days, and the order among them is by share over 30 days, which is not stated | Thinks Carmel Valley is slower than Encanto Neighborhoods | State the tie rule in the caption |
| 8.5 | It is 8.6 inches tall and has 31 rows | Cannot read it on a slide | Show the top five per type on the slide |

**Different chart form?** No. A dot plot with panels suits this comparison. Five communities per type instead of ten would make the title's point faster.

## Figure 9: share open more than 30 days by month and type

1. **Axes:** time runs left to right and the outcome is vertical. This is the standard layout.
2. **Color, size, shape:** color shows the request type, and names at the line ends mean color is not needed alone. Size and shape are not used.
3. **Panels or overlay:** overlay is right. There are three lines, they rarely hide each other, and they share one scale.
4. **Variable types:** months keep their order, and the share is a number on a continuous scale from 0 to 100%.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| 9.1 | Nothing shows how many requests are behind each point | Misses that March is also the busiest pothole month (3,890 requests, against 853 in October), so 1,650 requests waited over 30 days | Write the counts beside the two 42% labels |
| 9.2 | The December rise for potholes (14.4%, 192 of 1,332) has no label and is not in the title | Thinks the problem is only in February and March | **Fixed:** December is labeled 14%, and the caption gives the counts behind the three labels. |
| 9.3 | The title makes two points, potholes and streetlights | Is unsure which to look at first; the streetlight line is on top and catches the eye | Keep only the pothole point |
| 9.4 | The low months sit on the zero line | Cannot tell 2.1% from 0.2%, or see where the title's 2.1% comes from | Label May |

**Different chart form?** No. A line chart is the best form for a pattern over months.

## Figure 11: headline numbers with and without some records

1. **Axes:** the versions are vertical and the outcome is horizontal, again because the names are long. The order follows the steps, with all requests first.
2. **Color, size, shape:** one neutral gray, because no category is being shown.
3. **Panels or overlay:** one panel, but there are two outcomes and only one is drawn.
4. **Variable types:** a percentage as bars from zero suits its type. The median is a number shown only as text.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| 11.1 | The median is only text inside the bars, although it comes first in the title | Looks for 3 to 7 days in the bar lengths and does not find it | **Fixed:** the median has its own panel beside the share. |
| 11.2 | All five bars look equally important, but the title compares the first and last | Has to search for the two that matter | **Fixed:** the two compared versions are dark and the other three are light. |
| 11.3 | Leaving out duplicates lowers the share to 21.7%, the opposite of the title's direction, with no comment | Thinks every step raises the numbers, or that the bar is a mistake | Mention it in the caption |
| 11.4 | "Referred", "duplicates" and "crew-logged" are not explained | Cannot judge whether leaving them out is fair | Define them in the caption |
| 11.5 | The versions overlap, because four of them are parts of the first | Adds the bars up, or treats them as separate groups | Say so more plainly in the caption |

**Different chart form?** Yes. Two small panels side by side, median days and share over 30 days, would show both halves of the title.

## Figure 12: late requests still open or closed, by community

1. **Axes:** communities are vertical and the share is horizontal, because the names are long. They are sorted by the share still open, which matches the title.
2. **Color, size, shape:** color shows the status in its two fixed colors. Size and shape are not used.
3. **Panels or overlay:** one panel with stacked parts is right for two parts of a whole.
4. **Variable types:** the 0/1 status is drawn as two categories, not as a number scale, which is correct.

| # | Problem | What the reader would misread or miss | Possible fix |
|---|---|---|---|
| 12.1 | The order looks like a ranking of slowness, but it is by share still open | Takes Balboa Park as the slowest; by the figure's own rule it is Black Mountain Ranch (68.8% over 30 days, against 46.4%) | **Fixed:** the order is stated under the title, and each name carries its share over 30 days. |
| 12.2 | All bars have the same length | Misses that Downtown has 2,758 of the 3,958 late requests (70%) and Sabre Springs has 56 | Make the n column bolder, or add a bar of counts |
| 12.3 | Request type is hidden: from 61% (Downtown) to 95% (Balboa Park) of these late requests are streetlights | Takes the figure as being about communities in general, when it is mostly about streetlights | Say so in the caption |
| 12.4 | "Slowest" is defined only in the small caption | Assumes it means the longest median | Put the rule under the title |
| 12.5 | "Closed" includes 83 referred requests, 23 of the 36 in Mission Beach | Thinks the City finished those 23 | Show referred separately, or name Mission Beach in the caption |

**Different chart form?** No for the title's comparison: stacked bars show the split well. If the number of late requests matters more, stacked bars of counts would be better, but Downtown would dwarf the rest.

## Where to start

The five that misled the most for the least work were 3.2, 9.2, 11.1, 11.2 and 12.1. All five are fixed, and so are all five heat map problems. The other problems are still open.
