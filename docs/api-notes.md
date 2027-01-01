# External APIs

Core integrity does not call the network. Parsers are tested on fixtures. Live calls are attempted and recorded. A failure is reported; it is not invented.

| Provider | Use | URL |
| --- | --- | --- |
| Nager.Date | England and Wales public holidays, imported as academy-wide closures when `global` is true | `https://date.nager.at/api/v3/PublicHolidays/{year}/GB` |
| Nominatim | Geocode the two houses. The seed already has coordinates. | `https://nominatim.openstreetmap.org/search` |
| Open-Meteo | Courtyard recital advice for Riverside House only | `https://api.open-meteo.com/v1/forecast` |

The client sends `User-Agent: NorthbankRehearsal/1.0 (academy administration demo)`. Responses are stored in `ApiSnapshots`. If a live call fails, a later read can use the last valid snapshot and says so.

Open-Meteo advice is only for the outdoor courtyard. Indoor lessons are not moved because of weather.

Holiday import uses `Date` on an ISO date. If the machine cannot parse that form, the row is skipped and the published timetable is unchanged.
