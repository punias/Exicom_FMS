# FMS Cutover Master Data Upload Checklist

## Pre-Cutover Activities

### Week Before Cutover
- [ ] Review all master data templates
- [ ] Collect actual business data from stakeholders
- [ ] Validate data completeness and accuracy
- [ ] Create Business Partners in BP module
- [ ] Prepare CSV files with actual data
- [ ] Test upload programs in development system
- [ ] Create transport requests for upload programs
- [ ] Schedule cutover window with business team

### Day Before Cutover
- [ ] Final data validation
- [ ] Backup current system (if applicable)
- [ ] Verify all upload programs are available
- [ ] Prepare rollback plan
- [ ] Notify all stakeholders

## Cutover Day Activities

### Phase 1: System Preparation (30 minutes)
- [ ] Verify database tables are active
- [ ] Verify all data elements exist
- [ ] Check user authorizations
- [ ] Verify upload programs are active
- [ ] Test file access permissions

### Phase 2: Master Data Upload (2-3 hours)

#### Step 1: Truck Types (15 minutes)
- [ ] Execute program: `ZTRN_MD_UPLOAD_TRUCK_TYPE`
- [ ] Select file: `03_Truck_Type_Master_Template.csv`
- [ ] Verify upload success
- [ ] Validate data in SE16: `SELECT * FROM ztrn_truck_type`
- [ ] **Checkpoint**: Truck types uploaded ✓

#### Step 2: Routes (30 minutes)
- [ ] Execute program: `ZTRN_MD_UPLOAD_ROUTE`
- [ ] Select file: `01_Route_Master_Template.csv`
- [ ] Verify upload success
- [ ] Execute program for distances: `ZTRN_MD_UPLOAD_ROUTE` (or separate)
- [ ] Select file: `02_Route_Distance_Template.csv`
- [ ] Verify upload success
- [ ] Validate data: `SELECT * FROM ztrn_route_hdr`
- [ ] Validate distances: `SELECT * FROM ztrn_route_dist`
- [ ] **Checkpoint**: Routes uploaded ✓

#### Step 3: Business Partners (1 hour)
- [ ] Verify all transporters exist in BP module
- [ ] Create missing Business Partners if needed
- [ ] Note down BP numbers
- [ ] Update transporter CSV with actual BP numbers
- [ ] **Checkpoint**: BPs verified ✓

#### Step 4: Transporters (30 minutes)
- [ ] Execute program: `ZTRN_MD_UPLOAD_TRANSPORTER`
- [ ] Select file: `04_Transporter_Master_Template.csv`
- [ ] Verify upload success
- [ ] Validate data: `SELECT * FROM ztrn_transporter`
- [ ] **Checkpoint**: Transporters uploaded ✓

#### Step 5: Rate Cards (45 minutes)
- [ ] Execute program: `ZTRN_MD_UPLOAD_RATE_CARD`
- [ ] Select header file: `05_Rate_Card_Header_Template.csv`
- [ ] Select items file: `06_Rate_Card_Items_Template.csv`
- [ ] Verify upload success
- [ ] Validate headers: `SELECT * FROM ztrn_rate_hdr`
- [ ] Validate items: `SELECT * FROM ztrn_rate_itm`
- [ ] **Checkpoint**: Rate cards uploaded ✓

### Phase 3: Data Validation (1 hour)
- [ ] Run validation queries (see Cutover_Upload_Guide.md)
- [ ] Verify record counts match expected
- [ ] Check for data inconsistencies
- [ ] Verify foreign key relationships
- [ ] Test rate calculation with sample data
- [ ] Test transporter selection
- [ ] **Checkpoint**: Data validated ✓

### Phase 4: Integration Testing (1 hour)
- [ ] Create test freight order
- [ ] Test rate calculation
- [ ] Test transporter selection
- [ ] Test approval workflow
- [ ] Test FI posting (if applicable)
- [ ] **Checkpoint**: Integration tested ✓

## Post-Cutover Activities

### Immediate (Day 1)
- [ ] Document any issues encountered
- [ ] Update data if corrections needed
- [ ] Communicate cutover status to stakeholders
- [ ] Prepare cutover report

### Week 1
- [ ] Monitor system performance
- [ ] Address user queries
- [ ] Collect feedback
- [ ] Plan for improvements

## Rollback Procedure

If critical issues occur:

1. **Stop all uploads immediately**
2. **Document the issue**
3. **Delete uploaded data** (if needed):
   ```sql
   DELETE FROM ztrn_rate_itm;
   DELETE FROM ztrn_rate_hdr;
   DELETE FROM ztrn_transporter;
   DELETE FROM ztrn_route_dist;
   DELETE FROM ztrn_route_hdr;
   DELETE FROM ztrn_truck_type;
   ```
4. **Fix data issues**
5. **Re-attempt upload**

## Success Criteria

- [ ] All master data uploaded successfully
- [ ] No data errors or inconsistencies
- [ ] All validation queries pass
- [ ] Integration tests successful
- [ ] Business users can access and use the system
- [ ] Cutover report completed

## Sign-Off

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Cutover Lead | | | |
| Technical Lead | | | |
| Business Lead | | | |
| Quality Assurance | | | |

## Notes

- All times are estimates and may vary based on data volume
- Have backup plan ready
- Keep stakeholders informed throughout
- Document all deviations from plan

