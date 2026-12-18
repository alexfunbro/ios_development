# Orbit

A UIKit app with live space news and an interactive map of the Solar System.

**Team:** Iskander Bekishev (individual project)

## API

- [Spaceflight News API v4](https://api.spaceflightnewsapi.net/v4/docs/): articles, blogs and reports about spaceflight. Free, no API key.
- Planet positions are calculated on the device from orbital elements published by NASA/JPL
  ([Approximate Positions of the Planets](https://ssd.jpl.nasa.gov/planets/approx_pos.html)), so the Space tab works offline.

## Screens

| News list | Article | Filters |
|---|---|---|
| ![](Screenshots/news-list.png) | ![](Screenshots/article.png) | ![](Screenshots/filters.png) |

| Loading | Error | Solar System |
|---|---|---|
| ![](Screenshots/loading.png) | ![](Screenshots/error.png) | ![](Screenshots/solar-system.png) |

| Planet | Moon |
|---|---|
| ![](Screenshots/planet.png) | ![](Screenshots/moon.png) |

## Features

- **News tab:** a list from the API with Articles / Blogs / Reports tabs, a custom cell, loading and error states. The list reloads whenever the tab or the filters change.
- **Article screen:** pushed from the list, shows the full summary and opens the original article in Safari View Controller.
- **Filters screen:** presented modally, sends search text, sort order and an "only with images" switch back to the list through a custom delegate protocol.
- **Space tab:** a drawn Solar System with every planet at its real angle for the chosen date. A slider moves ±10 years in time. Tapping a planet opens its facts and moons, and each moon has its own screen.

## Swift packages

- **[Kingfisher](https://github.com/onevcat/Kingfisher):** downloads and caches images. It cancels a running download when a cell is reused, so a wrong image never appears after scrolling.

## Project structure

```
Orbit/
├── Models/        Article, NewsCategory, NewsFilter, CelestialBody, Planet, Moon
├── Services/      NewsService (URLSession + Codable), SolarSystemCatalog (local JSON)
├── Controllers/   detail, filters, solar system, planet and moon screens
├── Views/         SolarSystemView (custom drawing), BodyBadgeView
├── Extensions/    Formatters, UIColor+Hex
├── Resources/     SolarSystem.json
├── NewsListViewController.swift
└── NewsCell.swift
```
