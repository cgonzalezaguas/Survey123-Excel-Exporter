'''
================================================================================
This code can be use to import data taken on survey 123, the data is stored as a
feature hosted layer on arcgis online (it has to be public), then is imported as 
points df and intersected with areas of the ecological main structure of Bogota
to get the atribbutes of interest that in this case will be NOMBRE_TOT, and at
the end a report is created ina .xlsx file
================================================================================

'''

#Installing can importing packages
install.packages("pacman")


pacman::p_load("dplyr", "lubridate", "openxlsx", "readxl", "arcgis", 
               "arcgislayers", "sf", "mapview")

###PLEASE DO THIS BEFORE RUNNING THE SCRIPT THANK YOU!!!!!!
## yo can filter by year, and also by month if its puntual data
target_year <- 2026 # Change this value once at the top

# Entering the URL of the feature hosted layer
url<- "https://services6.arcgis.com/tbzY7EROAVsPjlhA/arcgis/rest/services/service_088c15063a81414f845fbcbb8970ed01/FeatureServer"

#importing the data from excel survey123
# Read the layer into R
splayer<-arc_open(url)
layer <-arc_open(paste0(splayer$url, "/0"))

#including poins info
points <- arc_select(layer, where = "1=1", fields = "*")
points<- st_drop_geometry(points)

#Includin species info to pints
tbl_numero_entrada <- arc_open(paste0(url, "/1"))
species  <- arc_select(tbl_numero_entrada, where = "1=1", fields = "*")
species <- st_drop_geometry(species)

# Convert the date column to a proper date-time format
points <- points %>%
  mutate(Fecha =ymd_hms(fecha))

#joining species table to points.
combined_data <- left_join(points, species, by = c("globalid" = "parentglobalid"))

# Rename the column#
combined_data <- combined_data %>%
  mutate(Clase = "Aves", tRegistro = "Visual")

# Filter the data and creating tables of monitoreo
dat <- combined_data %>%
  filter(year(fecha)== target_year,
         tipo_de_actividad %in% "Monitoreo" ) %>%
  select(fecha,Clase,orden,family,especie,nombre_com_n,tRegistro, 
         abundancia,frente_de_obra,tipo_moa,observaciones,X,Y)

#creatting sf object
pdata <- st_as_sf(dat, coords = c("X", "Y"), crs = 4326 )

#import Shapefile with EEP as sf object
EEP_Viaducto <- st_read("EEP/EEP_Viaducto.shp")

#Projecting to the same coordinates
pdata <- st_transform(pdata, st_crs(EEP_Viaducto))

#Intersecting data
intdata <- st_intersection(pdata,EEP_Viaducto %>%
                             select(NOMBRE_TOT))

# Remove the geometry column
intdata_excel <- st_drop_geometry(intdata)

# Save to an Excel file
write.xlsx( intdata_excel,
            "Intersection_Data.xlsx",
            overwrite = TRUE)
