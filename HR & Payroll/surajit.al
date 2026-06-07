page 33066415 Surajit
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    //  SourceTable = TableName;


    layout
    {
        area(Content)
        {

        }

    }

    actions
    {
        area(Processing)
        {
            action("ComponantValidate")
            {
                trigger OnAction()
                var
                    PayrollLineDetails: Record "Payroll Line Detail";
                begin
                    PayrollLineDetails.Reset();
                    PayrollLineDetails.SetRange("Payroll No.", 'PAY0007');
                    if PayrollLineDetails.FindSet() then
                        repeat
                            PayrollLineDetails.Validate("Component Code");
                            PayrollLineDetails.Modify();
                        until PayrollLineDetails.Next() = 0;
                end;
            }
            action(UpdateFullName)
            {

                trigger OnAction()
                var
                    EmployeeRec: Record Employee;
                begin
                    if EmployeeRec.FindSet() then
                        repeat
                        begin
                            EmployeeRec.Validate("First Name");
                            EmployeeRec.Validate("Middle Name");
                            EmployeeRec.Validate("Last Name");
                            EmployeeRec.Modify(true);
                        end;
                        until EmployeeRec.Next() = 0;
                end;

            }
            action(DeleteVeriableLedger)
            {

                trigger OnAction()
                var
                    PVariableLedgerEntry: Record "Payroll Variable Ledger Entry";
                begin
                    PVariableLedgerEntry.DeleteAll();
                    Message('Entry has been deleted sucessfully');
                end;

            }
            action(Statutory)
            {
                trigger OnAction()
                var
                    PayrolldetailLine: Record "Payroll Line Detail";
                begin
                    PayrolldetailLine.Reset();
                    if PayrolldetailLine.FindSet() then
                        repeat
                            PayrolldetailLine.Validate("Payroll No.");
                            PayrolldetailLine.Modify();
                        until PayrolldetailLine.Next() = 0;
                    Message('Statutory calculation completed.');
                end;
            }
            action(SlaryPaymentLine)
            {
                Visible = false;
                trigger OnAction()
                var
                    SPL: Record "Salary Payment Line";
                begin
                    spl.DeleteAll();
                    Message('salary payment Line Deleted succefully.');
                end;
            }
            action(BulkDelete)
            {
                Caption = 'BulkDelete';
                Promoted = true;
                PromotedCategory = Process;
                // Visible = false;
                trigger OnAction()
                var
                    GL: Record 17;
                    SIH: Record "Sales Invoice Header";
                    SIL: Record "Sales Invoice Line";
                    SCRMemo: Record "Sales Cr.Memo Header";
                    SCRmemoline: Record "Sales Cr.Memo Line";
                    SalesInvoiceLine: Record "Sales Invoice Line";
                    SalesShipmentHeader: Record "Sales Shipment Header";
                    salesshipmentline: Record "Sales Shipment Line";
                    Vendor: Record Vendor;
                    VendorledgerEntry: Record "Vendor Ledger Entry";
                    PurchaseHeader: Record "Purchase Header";
                    PurchaseLine: Record "Purchase Line";
                    CustomerLedgerEntry: Record "Cust. Ledger Entry";
                    PurchaseReceiptLedger: Record "Purch. Rcpt. Header";
                    PurchReciptLine: Record "Purch. Rcpt. Line";
                    Items: Record Item;
                    DetailCustomerLedgerEntry: Record "Detailed Cust. Ledg. Entry";
                    GLRegistered: Record "G/L Register";
                    //    StdFeeInvoiceDisc: Record StdFeeInvoiceDisc;
                    //    stuFeeAdjHeader: Record "Student Fee Adjustment Header";
                    //     StuFeeAdjLine: Record "Student Fee Adjustment Line";
                    //      StuDeductionBatchHeader: Record "Student Deduction Batch Header";
                    //      StuDeducBatchLine: Record "Student Deduction Batch Line";
                    //      YearlyStudentDetails: Record "Yearly Student Details";
                    //       StudFeeInvoiceHistory: Record "Student Fee Invoice History";
                    //      PaymentCollection: Record "Payment Collection";
                    //        CalenderPayroll: Record "Calender Payroll";
                    //       EmployeePayElement: Record "Employee Pay Element";
                    //         EmployeeOtherPayElement: Record "Employee Other Pay Element";
                    //         MedicalReimbrushmentLine: Record "Medical Reimbrushment Line";
                    //       MedicalReimbrushmentHeader: Record "Medical Reimbrushment Header";
                    //         InsuranceOtherHeader: Record "Insurance & Other Header";
                    //         InsuranceOtherLine: Record "Insurance & Other Line";
                    //         PayrollMonthYear: Record "Payroll Month & Year";
                    //         MonthlyAttendanceEmployee: Record "Monthly Attendance Employee";
                    //         DailyAttendanceEmployee: Record "Daily Attendance Employee";
                    //         UpdateEmpPayElementHeader: Record "Update Emp Pay Element Header";
                    //        UpdateEmpPayElementLine: Record "Update Emp. Pay Element Line";
                    //         EmployeeDocuments: Record "Employee Documents";
                    //         PayArrierRevisionHeader: Record "Pay Arrier Revision Header";
                    //        PayArrierRevisionLine: Record "Pay Arrier Revision Line";
                    //         PayArrierRevisionElements: Record "Pay Arrier Revision Elements";
                    BankAccountLedgerEntry: Record "Bank Account Ledger Entry";

                    PayrollVariableEntry: Record "Payroll Variable Entry";
                    PayrollVariableEntryLine: Record "Payroll Variable Entry Line";
                    PayrollVariableEntryLedger: Record "Payroll Variable Ledger Entry";
                    PayrollHeader: Record "Payroll Header";
                    PayrollLine: Record "Payroll Line";
                    EmployeeLedgerEntry: Record "Employee Ledger Entry";
                    dedailEmployeeLedgerEntry: Record "Detailed Employee Ledger Entry";






                begin

                    if Confirm('Do you wants to bulk delete', true) then begin
                        gl.DeleteAll();
                        SIH.DeleteAll();
                        SIL.DeleteAll();
                        SCRMemo.DeleteAll();
                        SCRmemoline.DeleteAll();
                        SalesInvoiceLine.DeleteAll();
                        SalesShipmentHeader.DeleteAll();
                        salesshipmentline.DeleteAll();
                        Vendor.DeleteAll();
                        VendorledgerEntry.DeleteAll();
                        PurchaseHeader.DeleteAll();
                        PurchaseLine.DeleteAll();
                        CustomerLedgerEntry.DeleteAll();
                        PurchaseReceiptLedger.DeleteAll();
                        PurchReciptLine.DeleteAll();
                        Items.DeleteAll();
                        DetailCustomerLedgerEntry.DeleteAll();
                        GLRegistered.DeleteAll();
                        // StdFeeInvoiceDisc.DeleteAll();
                        // stuFeeAdjHeader.DeleteAll();
                        // StuFeeAdjLine.DeleteAll();
                        // StuDeductionBatchHeader.DeleteAll();
                        // StuDeducBatchLine.DeleteAll();
                        // YearlyStudentDetails.DeleteAll();
                        // StudFeeInvoiceHistory.DeleteAll();
                        // PaymentCollection.DeleteAll();
                        // CalenderPayroll.DeleteAll();
                        // EmployeePayElement.DeleteAll();
                        // EmployeeOtherPayElement.DeleteAll();

                        // MedicalReimbrushmentLine.DeleteAll();
                        // MedicalReimbrushmentHeader.DeleteAll();

                        // InsuranceOtherLine.DeleteAll();
                        // InsuranceOtherHeader.DeleteAll();

                        // PayrollMonthYear.DeleteAll();

                        // MonthlyAttendanceEmployee.DeleteAll();
                        // DailyAttendanceEmployee.DeleteAll();

                        // UpdateEmpPayElementLine.DeleteAll();
                        // UpdateEmpPayElementHeader.DeleteAll();

                        // EmployeeDocuments.DeleteAll();

                        // PayArrierRevisionElements.DeleteAll();
                        // PayArrierRevisionLine.DeleteAll();
                        // PayArrierRevisionHeader.DeleteAll();

                        // ⚠️ Be careful
                        BankAccountLedgerEntry.DeleteAll();
                        PayrollVariableEntry.DeleteAll();
                        PayrollVariableEntryLine.DeleteAll();
                        PayrollVariableEntryLedger.DeleteAll();
                        PayrollHeader.DeleteAll();
                        PayrollLine.DeleteAll();
                        EmployeeLedgerEntry.DeleteAll();
                        dedailEmployeeLedgerEntry.DeleteAll();
                    end;

                end;

            }
        }
    }
}