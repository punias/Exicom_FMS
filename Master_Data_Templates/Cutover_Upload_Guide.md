# Freight Management System - Master Data Upload Guide

## Overview
This guide provides step-by-step instructions for uploading master data during system cutover and initial setup.

## Prerequisites
1. All database tables must be created and activated
2. All data elements must be defined
3. Business Partners must be created in SAP BP module before uploading transporters
4. Upload programs must be created and activated

## Upload Sequence
Follow this sequence for data upload:

1. **Truck Types** (ZTRN_TRUCK_TYPE)
2. **Routes** (ZTRN_ROUTE_HDR and ZTRN_ROUTE_DIST)
3. **Business Partners** (Create in BP module first)
4. **Transporters** (ZTRN_TRANSPORTER)
5. **Rate Card Headers** (ZTRN_RATE_HDR)
6. **Rate Card Items** (ZTRN_RATE_ITM)

## File Templates

### 1. Truck Type Master (03_Truck_Type_Master_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes (first row contains column names)
- **Required Fields**: TRUCK_TYPE, TRUCK_TYPE_DESC, CAPACITY_TON, CAPACITY_CBM, ACTIVE
- **Upload Program**: ZTRN_MD_UPLOAD_TRUCK_TYPE

**Sample Data:**
```
TRUCK_TYPE,TRUCK_TYPE_DESC,CAPACITY_TON,CAPACITY_CBM,ACTIVE
TT001,Small Truck (1-5 Ton),5.00,15.00,X
```

### 2. Route Master Header (01_Route_Master_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes
- **Required Fields**: ROUTE_ID, ROUTE_DESC, SOURCE_LOC, SOURCE_LOC_DESC, DEST_LOC, DEST_LOC_DESC, ACTIVE
- **Upload Program**: ZTRN_MD_UPLOAD_ROUTE

**Sample Data:**
```
ROUTE_ID,ROUTE_DESC,SOURCE_LOC,SOURCE_LOC_DESC,DEST_LOC,DEST_LOC_DESC,ACTIVE
R001,Mumbai to Delhi,MUMBAI,Mumbai - Maharashtra,DELHI,Delhi - NCR,X
```

### 3. Route Distance (02_Route_Distance_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes
- **Required Fields**: ROUTE_ID, DIST_KM, TRANSIT_DAYS, ROUTE_TYPE, TOLL_CHARGES
- **Upload Program**: ZTRN_MD_UPLOAD_ROUTE (combined with header)

**Sample Data:**
```
ROUTE_ID,DIST_KM,TRANSIT_DAYS,ROUTE_TYPE,TOLL_CHARGES
R001,1400,2,N,2500.00
```

### 4. Transporter Master (04_Transporter_Master_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes
- **Required Fields**: BP_NO, GST_NO, PAN_NO, FLEET_SIZE, RATING, ACTIVE, CONTACT_PERSON, CONTACT_PHONE, CONTACT_EMAIL
- **Upload Program**: ZTRN_MD_UPLOAD_TRANSPORTER
- **Important**: BP_NO must exist in Business Partner module before upload

**Sample Data:**
```
BP_NO,GST_NO,PAN_NO,FLEET_SIZE,RATING,ACTIVE,CONTACT_PERSON,CONTACT_PHONE,CONTACT_EMAIL
BP001,27AABCU9603R1ZX,ABCDE1234F,25,4.5,X,John Smith,+91-9876543210,john.smith@transporter.com
```

### 5. Rate Card Header (05_Rate_Card_Header_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes
- **Required Fields**: RATE_ID, BP_NO, VALID_FROM, VALID_TO, CURRENCY, STATUS
- **Upload Program**: ZTRN_MD_UPLOAD_RATE_CARD
- **Date Format**: YYYYMMDD (e.g., 20240101)

**Sample Data:**
```
RATE_ID,BP_NO,VALID_FROM,VALID_TO,CURRENCY,STATUS
RC001,BP001,20240101,20241231,INR,A
```

### 6. Rate Card Items (06_Rate_Card_Items_Template.csv)
- **File Format**: CSV with comma separator
- **Header Row**: Yes
- **Required Fields**: RATE_ID, ITEM_NO, ROUTE_ID, TRUCK_TYPE, RATE_PER_KM, LOADING_CHARGES, UNLOADING_CHARGES, MIN_CHARGE
- **Upload Program**: ZTRN_MD_UPLOAD_RATE_CARD
- **Important**: RATE_ID must exist in Rate Card Header table

**Sample Data:**
```
RATE_ID,ITEM_NO,ROUTE_ID,TRUCK_TYPE,RATE_PER_KM,LOADING_CHARGES,UNLOADING_CHARGES,MIN_CHARGE
RC001,10,R001,TT001,25.00,500.00,500.00,5000.00
```

## Upload Steps

### Step 1: Prepare Data Files
1. Download templates from `Master_Data_Templates` folder
2. Fill in your actual data following the template format
3. Ensure all required fields are populated
4. Validate data:
   - No duplicate keys
   - Foreign key references exist
   - Date formats are correct (YYYYMMDD)
   - Numeric fields contain valid numbers
   - Active flag is 'X' or blank

### Step 2: Create Upload Programs
1. Create ABAP programs from `Upload_Programs` folder:
   - ZTRN_MD_UPLOAD_TRUCK_TYPE
   - ZTRN_MD_UPLOAD_ROUTE
   - ZTRN_MD_UPLOAD_TRANSPORTER
   - ZTRN_MD_UPLOAD_RATE_CARD
2. Activate all programs

### Step 3: Execute Uploads

#### Upload Truck Types
1. Transaction: `SE38`
2. Program: `ZTRN_MD_UPLOAD_TRUCK_TYPE`
3. Execute (F8)
4. Select file: `03_Truck_Type_Master_Template.csv`
5. Click Execute
6. Verify success message

#### Upload Routes
1. Transaction: `SE38`
2. Program: `ZTRN_MD_UPLOAD_ROUTE`
3. Execute (F8)
4. Select file: `01_Route_Master_Template.csv`
5. Click Execute
6. Upload distance file: `02_Route_Distance_Template.csv` (separate upload or extend program)

#### Upload Transporters
**Important**: Create Business Partners first!
1. Transaction: `BP` (Business Partner)
2. Create all transporters as Business Partners
3. Note down BP numbers
4. Update CSV file with actual BP numbers
5. Transaction: `SE38`
6. Program: `ZTRN_MD_UPLOAD_TRANSPORTER`
7. Execute and select file: `04_Transporter_Master_Template.csv`

#### Upload Rate Cards
1. Transaction: `SE38`
2. Program: `ZTRN_MD_UPLOAD_RATE_CARD`
3. Execute (F8)
4. Select header file: `05_Rate_Card_Header_Template.csv`
5. Select items file: `06_Rate_Card_Items_Template.csv`
6. Click Execute

## Validation Queries

After upload, validate data using these queries:

### Check Truck Types
```sql
SELECT * FROM ztrn_truck_type WHERE active = 'X'
```

### Check Routes
```sql
SELECT h.*, d.dist_km, d.transit_days
FROM ztrn_route_hdr h
LEFT JOIN ztrn_route_dist d ON h.route_id = d.route_id
WHERE h.active = 'X'
```

### Check Transporters
```sql
SELECT t.*, bp.businesspartnerfullname
FROM ztrn_transporter t
LEFT JOIN I_BusinessPartner bp ON t.bp_no = bp.businesspartner
WHERE t.active = 'X'
```

### Check Rate Cards
```sql
SELECT h.rate_id, h.bp_no, h.valid_from, h.valid_to,
       COUNT(i.item_no) as item_count
FROM ztrn_rate_hdr h
LEFT JOIN ztrn_rate_itm i ON h.rate_id = i.rate_id
WHERE h.status = 'A'
GROUP BY h.rate_id, h.bp_no, h.valid_from, h.valid_to
```

## Error Handling

### Common Errors

1. **Duplicate Key Error**
   - Check for duplicate primary keys in your data
   - Remove duplicates or update existing records

2. **Foreign Key Violation**
   - Ensure referenced records exist (e.g., BP_NO in BP table)
   - Check ROUTE_ID, TRUCK_TYPE, etc. exist before referencing

3. **Invalid Date Format**
   - Dates must be in YYYYMMDD format
   - Check for valid dates (e.g., not 13th month)

4. **Missing Required Fields**
   - Ensure all mandatory fields are populated
   - Check for blank values in required columns

5. **Data Type Mismatch**
   - Numeric fields must contain numbers only
   - Check decimal separators (use period, not comma)

### Rollback Procedure
If upload fails:
1. Check error messages in program output
2. Fix data issues in CSV file
3. Delete incorrect records from database:
   ```sql
   DELETE FROM ztrn_route_hdr WHERE route_id = 'R001'
   ```
4. Re-upload corrected file

## Post-Upload Activities

1. **Data Validation**
   - Run validation queries
   - Verify record counts match expected
   - Check for data inconsistencies

2. **Integration Testing**
   - Test rate calculation with uploaded data
   - Verify transporter selection works
   - Test order creation

3. **User Training**
   - Train users on master data maintenance
   - Document any customizations

## Support Contacts

For issues during cutover:
- Technical Team: [Contact]
- Business Team: [Contact]
- Cutover Lead: [Contact]

## Version History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2024-01-01 | FMS Team | Initial version |

