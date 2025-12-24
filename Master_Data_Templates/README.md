# Master Data Templates for FMS Cutover

## Folder Structure

```
Master_Data_Templates/
├── 01_Route_Master_Template.csv
├── 02_Route_Distance_Template.csv
├── 03_Truck_Type_Master_Template.csv
├── 04_Transporter_Master_Template.csv
├── 05_Rate_Card_Header_Template.csv
├── 06_Rate_Card_Items_Template.csv
├── Upload_Programs/
│   ├── ZTRN_MD_UPLOAD_ROUTE.abap
│   ├── ZTRN_MD_UPLOAD_TRANSPORTER.abap
│   ├── ZTRN_MD_UPLOAD_RATE_CARD.abap
│   └── ZTRN_MD_UPLOAD_TRUCK_TYPE.abap
├── Cutover_Upload_Guide.md
└── README.md
```

## Quick Start

1. **Review Templates**: Open CSV files and understand the data structure
2. **Prepare Your Data**: Fill templates with actual business data
3. **Create Upload Programs**: Import ABAP programs from `Upload_Programs` folder
4. **Follow Upload Sequence**: Use `Cutover_Upload_Guide.md` for detailed steps
5. **Validate Data**: Run validation queries after each upload

## Template Files

### 1. Route Master (01_Route_Master_Template.csv)
Contains route header information including source and destination locations.

**Key Fields:**
- ROUTE_ID: Unique route identifier
- SOURCE_LOC / DEST_LOC: Location codes
- ACTIVE: X for active routes

### 2. Route Distance (02_Route_Distance_Template.csv)
Contains distance and transit information for each route.

**Key Fields:**
- ROUTE_ID: Links to route header
- DIST_KM: Distance in kilometers
- TRANSIT_DAYS: Expected transit time

### 3. Truck Type Master (03_Truck_Type_Master_Template.csv)
Defines available truck types with capacity information.

**Key Fields:**
- TRUCK_TYPE: Unique truck type code
- CAPACITY_TON: Weight capacity
- CAPACITY_CBM: Volume capacity

### 4. Transporter Master (04_Transporter_Master_Template.csv)
Contains transporter/vendor information.

**Important:** BP_NO must exist in Business Partner module before upload.

**Key Fields:**
- BP_NO: Business Partner number (must exist in BP)
- GST_NO: GST registration number
- RATING: Transporter rating (0-5)

### 5. Rate Card Header (05_Rate_Card_Header_Template.csv)
Rate card master information.

**Key Fields:**
- RATE_ID: Unique rate card identifier
- BP_NO: Links to transporter
- VALID_FROM / VALID_TO: Validity period (YYYYMMDD format)

### 6. Rate Card Items (06_Rate_Card_Items_Template.csv)
Detailed rate information for each route and truck type combination.

**Key Fields:**
- RATE_ID: Links to rate card header
- ROUTE_ID: Route for this rate
- TRUCK_TYPE: Truck type for this rate
- RATE_PER_KM: Base rate per kilometer

## Upload Programs

All upload programs are located in `Upload_Programs/` folder:

1. **ZTRN_MD_UPLOAD_TRUCK_TYPE**: Uploads truck types
2. **ZTRN_MD_UPLOAD_ROUTE**: Uploads routes and distances
3. **ZTRN_MD_UPLOAD_TRANSPORTER**: Uploads transporter data
4. **ZTRN_MD_UPLOAD_RATE_CARD**: Uploads rate card headers and items

### How to Use Upload Programs

1. Create program in SE38
2. Copy code from .abap file
3. Activate program
4. Execute program (F8)
5. Select CSV file using F4 help
6. Click Execute
7. Review output for success/errors

## Data Validation

After upload, validate using these methods:

1. **Transaction SE16**: View tables directly
2. **SQL Queries**: Use SE11 or ADT
3. **Custom Reports**: Create validation reports if needed

## Notes

- All CSV files use comma (,) as separator
- First row contains column headers (will be skipped during upload)
- Date format: YYYYMMDD (e.g., 20240101)
- Active flag: Use 'X' for active, blank for inactive
- Numeric fields: Use period (.) for decimals
- Ensure all foreign key references exist before upload

## Support

Refer to `Cutover_Upload_Guide.md` for detailed step-by-step instructions.

