# Survey123 to Excel Report

This R script automates the creation of ecological monitoring reports from Survey123 data stored in ArcGIS Online.

## Features

- Connects directly to a public Survey123 Hosted Feature Layer.
- Imports monitoring records and related species tables.
- Joins survey points with species information.
- Filters records by year and activity type.
- Converts records to spatial (`sf`) objects.
- Performs a spatial intersection with the Ecological Main Structure (EEP) polygons to assign environmental attributes.
- Exports the final dataset as a formatted Excel file.

## Workflow

1. Download Survey123 data from ArcGIS Online.
2. Join point and species tables.
3. Filter monitoring records.
4. Convert coordinates into spatial features.
5. Intersect points with the EEP shapefile.
6. Export the results to an Excel report.
