# Limitations

- This is a single-user desktop file. There is no concurrent multi-user server, and none was added with an excluded 4D server feature.
- Times are minutes, not 4D time fields. Overnight lessons are out of scope.
- Substitute proposals ignore travel time between houses. They do require qualification, leave, weekly cap, and no teacher overlap.
- The desk shows the academy week as a live text strip (counts by date), not a drawn bar chart. `GRAPH` is unimplemented in tool4d, and `SVG EXPORT TO PICTURE` returned an empty picture in the headless runtime. The lesson list under the strip is the drill-down.
- Public-holiday import depends on `Date` parsing an ISO string, and on the network. The seeded half term does not.
- Nominatim and Open-Meteo are advisory. A failed call does not change a confirmed lesson.
- Preferences apply the 4D colour scheme (light, dark, or inherited). The desk chrome is still ink and brass; it does not repaint every rectangle from the preference file.
- The demonstration has twelve pupils and six published series, not the full academy roll. The rules are the same at a larger volume; the sample is sized so a reviewer can see the week.
- Hero, house, and brochure images are generated illustrations. They are not photographs and not screenshots.
- GUI captures require a non-headless 4D process. `tool4d` runs the acceptance suite headlessly. A capture is labeled runtime only when `FORM SCREENSHOT` wrote the file.
