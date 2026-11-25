# Resize requests by size

One week of access logs, product image endpoint only.

| Requested width | Share of requests |
|---:|---:|
| 320 | 31% |
| 640 | 27% |
| 960 | 18% |
| 1280 | 12% |
| 1920 | 7% |
| 2400 | 1% |
| anything else | 4% |

The "anything else" bucket is 212 distinct widths, almost all from one
partner embed that computes sizes from the viewport.

On-the-fly resize cost, measured on a staging worker: about 180 ms for a
1920px output from a 4000px source, about 60 ms for 640px.
