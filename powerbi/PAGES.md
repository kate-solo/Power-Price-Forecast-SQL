# Report pages (three)

Slicers on every page: Year, Season. Source line on every page: "Bundesnetzagentur | SMARD.de, CC BY 4.0. Value at day-ahead prices, not the real balancing cost."

## 1. Overview: "The forecast is off by about 7%, worth over a billion euros a year"
| Visual | Question | Fields |
|---|---|---|
| Four cards | How big is the problem? | Net Error %, Error Value EUR m, Actual TWh, Negative Price Hours |
| Clustered columns | Is it getting better? | Year × Net Error % |
| Columns | What is it worth each month? | Month × Error Value EUR m |

## 2. Time of day: "The miss is largest at midday, but worth most in the evening"
| Visual | Question | Fields |
|---|---|---|
| Two column charts, one above the other, same hour axis | When is the miss large, and when is it expensive? | Hour × average of `System Hour[abs_error_mwh]`; Hour × Error Value EUR m |
| Matrix with colour scale | Which season and block carries the most money per hour? | Season × Time block × average of `System Hour[error_value_eur]` |

## 3. Technology and negative prices: "Offshore wind is hardest to forecast, and negative prices are a separate story"
| Visual | Question | Fields |
|---|---|---|
| Bar chart | Which technology is hardest to forecast? | Technology × Technology Error % |
| Clustered columns | Is output above or below forecast? | Year × Bias %, by Technology |
| Two cards | What happens when prices are below zero? | Negative Price Hours, Below Forecast When Negative % |

Do not use a second value axis on any chart. Use one colour for all technologies unless they share a chart.
