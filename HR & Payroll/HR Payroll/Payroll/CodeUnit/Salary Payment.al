codeunit 33066364 "Salary Payment"
{
    procedure CalculateSalaryPayment(var Header: Record "Salary Payment Header")
    var
        PayrollLine: Record "Payroll Line";
        SalaryPaymentLine: Record "Salary Payment Line";
        Employee: Record Employee;
        EmployeeLedgerEntry: Record "Employee Ledger Entry";
        LineNo: Integer;
    begin
        if Header.Status = Header.Status::Posted then
            Error('Posted salary payment cannot be recalculated.');
        Header.TestField("Payroll No.");
        SalaryPaymentLine.Reset();
        SalaryPaymentLine.SetRange("Payment No.", Header."Payment No.");

        if SalaryPaymentLine.FindFirst() then begin
            if not Confirm(
                'Existing salary payment lines will be deleted and recalculated. Do you want to continue?',
                false)
            then
                exit;

            SalaryPaymentLine.DeleteAll();
        end;

        Header."Total Amount" := 0;
        Header."Total Employees" := 0;

        LineNo := 0;

        PayrollLine.Reset();
        PayrollLine.SetRange("Payroll No.", Header."Payroll No.");

        if PayrollLine.FindSet() then
            repeat
                if PayrollLine."Net Salary" = 0 then
                    continue;
                LineNo += 10000;

                SalaryPaymentLine.Init();
                SalaryPaymentLine."Payment No." := Header."Payment No.";
                SalaryPaymentLine."Line No." := LineNo;
                SalaryPaymentLine.Validate("Employee No.", PayrollLine."Employee No.");
                Clear(EmployeeLedgerEntry);
                EmployeeLedgerEntry.Reset();
                EmployeeLedgerEntry.SetRange("Employee No.", PayrollLine."Employee No.");
                EmployeeLedgerEntry.SetRange(Open, true);

                // Payroll posting uses Salary Cycle Code as Document No.
                EmployeeLedgerEntry.SetRange("Document No.", Header."Salary Cycle Code");
                EmployeeLedgerEntry.SetFilter(Amount, '<0');

                if EmployeeLedgerEntry.FindFirst() then
                    SalaryPaymentLine."Employee Ledger Entry No." := EmployeeLedgerEntry."Entry No.";
                SalaryPaymentLine."Net Salary" := PayrollLine."Net Salary";

                SalaryPaymentLine.Insert();

                Header."Total Employees" += 1;
                Header."Total Amount" += PayrollLine."Net Salary";

            until PayrollLine.Next() = 0;
        if Header."Total Employees" = 0 then
            Error('No employees found for payroll %1.', Header."Payroll No.");
        Header.Status := Header.Status::Calculated;
        Header.Modify();
        Message(
    '%1 employee(s) loaded. Total Salary Amount: %2',
    Header."Total Employees",
    Header."Total Amount");
    end;

    procedure PostSalaryPayment(var Header: Record "Salary Payment Header")
    var
        SalaryPaymentLine: Record "Salary Payment Line";
        EmployeeLedgerEntry: Record "Employee Ledger Entry";
        GenJnlLine: Record "Gen. Journal Line";
        GenJnlPostBatch: Codeunit "Gen. Jnl.-Post Batch";
        PayrollSetup: Record "HRPayroll Setup";
        LineNo: Integer;
    begin
        // Validation
        if Header.Status <> Header.Status::Calculated then
            Error('Salary payment must be calculated before posting.');

        Header.TestField("Bank Account No.");

        PayrollSetup.Get();

        SalaryPaymentLine.Reset();
        SalaryPaymentLine.SetRange("Payment No.", Header."Payment No.");

        if not SalaryPaymentLine.FindFirst() then
            Error('Nothing to post.');

        // Clear existing journal lines for this document
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
        GenJnlLine.SetRange("Document No.", Header."Payment No.");
        GenJnlLine.DeleteAll();

        LineNo := 10000;

        SalaryPaymentLine.Reset();
        SalaryPaymentLine.SetRange("Payment No.", Header."Payment No.");

        if SalaryPaymentLine.FindSet() then
            repeat

                // Apply against salary ledger entry
                if SalaryPaymentLine."Employee Ledger Entry No." <> 0 then begin
                    if EmployeeLedgerEntry.Get(
                        SalaryPaymentLine."Employee Ledger Entry No.")
                    then begin
                        EmployeeLedgerEntry."Applies-to ID" := Header."Payment No.";
                        EmployeeLedgerEntry.Modify();
                    end;
                end;

                GenJnlLine.Init();

                GenJnlLine."Journal Template Name" :=
                    PayrollSetup."Journal Template Name";

                GenJnlLine."Journal Batch Name" :=
                    PayrollSetup."Journal Batch Name";

                GenJnlLine."Line No." := LineNo;

                GenJnlLine."Posting Date" := Header."Posting Date";
                GenJnlLine."Document No." := Header."Payment No.";

                GenJnlLine."Account Type" :=
                    GenJnlLine."Account Type"::Employee;

                GenJnlLine.Validate(
                    "Account No.",
                    SalaryPaymentLine."Employee No.");

                GenJnlLine.Description :=
                    StrSubstNo(
                        'Salary Payment %1',
                        Header."Salary Cycle Code");

                // Positive amount closes the negative salary entry
                GenJnlLine.Validate(
                    Amount,
                    SalaryPaymentLine."Net Salary");

                GenJnlLine."Bal. Account Type" :=
                    GenJnlLine."Bal. Account Type"::"Bank Account";

                GenJnlLine.Validate(
                    "Bal. Account No.",
                    Header."Bank Account No.");

                GenJnlLine."Applies-to ID" :=
                    Header."Payment No.";

                GenJnlLine.Insert(true);

                LineNo += 10000;

            until SalaryPaymentLine.Next() = 0;

        // Post Journal
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");

        GenJnlPostBatch.Run(GenJnlLine);

        // Update Header
        Header.Status := Header.Status::Posted;
        Header."Document No." := Header."Payment No.";
        Header.Modify();

        Message(
            '%1 employee salary payment(s) posted successfully.',
            Header."Total Employees");
    end;


    var
        myInt: Integer;
}