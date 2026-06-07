codeunit 33066363 "Payroll Posting"
{
    // ============================================================
    // 🔥 POSTING Process START
    // ============================================================

    procedure PostPayroll(var PayrollHeader: Record "Payroll Header")
    var
        PayrollLine: Record "Payroll Line";
        PayrollSetup: Record "HRPayroll Setup";
        StartGLEntry: Integer;
        StartEmpEntry: Integer;
    begin
        if PayrollHeader.Status <> PayrollHeader.Status::Processed then
            Error('Payroll must be processed');

        if PayrollHeader.Status = PayrollHeader.Status::Posted then
            Error('Already posted');
        if not ValidateAttendanceBeforePosting(PayrollHeader."Payroll No.") then
            exit;
        PayrollSetup.Get();

        ClearExistingJournal(PayrollHeader, PayrollSetup);

        PayrollLine.SetRange("Payroll No.", PayrollHeader."Payroll No.");

        if PayrollLine.FindSet() then
            repeat
                PostEmployee(PayrollHeader, PayrollLine, PayrollSetup);
            until PayrollLine.Next() = 0;

        // 🔹 Capture entry start
        GetLastEntries(StartGLEntry, StartEmpEntry);

        // 🔹 Post journal
        PostJournalBatch(PayrollSetup);

        // 🔹 Register
        InsertPayrollRegister(PayrollHeader, PayrollSetup, StartGLEntry, StartEmpEntry);

        PayrollHeader.Status := PayrollHeader.Status::Posted;
        PayrollHeader.Modify();
    end;

    local procedure UpdateAttendancePosted(PayrollHeader: Record "Payroll Header")
    var
        Attendance: Record "Employee Attendance";
    begin
        Attendance.SetRange(Date, PayrollHeader."Payroll Start Date", PayrollHeader."Payroll End Date");

        if Attendance.FindSet() then
            repeat
                Attendance.Posted := true;
                Attendance.Modify();
            until Attendance.Next() = 0;
    end;

    local procedure ValidateAttendanceBeforePosting(PayrollNo: Code[20]): Boolean
    var
        PayrollLine: Record "Payroll Line";
        ErrorText: Text;
    begin
        PayrollLine.SetRange("Payroll No.", PayrollNo);

        if PayrollLine.FindSet() then
            repeat
                if PayrollLine."Total Days" <> PayrollLine.PaidDays then begin
                    ErrorText +=
                        StrSubstNo(
                            'Employee %1: Total Days (%2) ≠ Paid Days (%3)\',
                            PayrollLine."Employee No.",
                            PayrollLine."Total Days",
                            PayrollLine.PaidDays
                        );
                end;
            until PayrollLine.Next() = 0;
        if ErrorText <> '' then
            exit(
            Confirm(
                'Some employees have attendance mismatch:\' +
                ErrorText +
                '\Do you want to continue?',
                false
            )
        );
        exit(true);


    end;

    local procedure ClearExistingJournal(
            PayrollHeader: Record "Payroll Header";
            PayrollSetup: Record "HRPayroll Setup")
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
        GenJnlLine.SetRange("Document No.", PayrollHeader."Payroll No.");

        if GenJnlLine.FindFirst() then
            GenJnlLine.DeleteAll();
    end;

    local procedure PostEmployee(
       PayrollHeader: Record "Payroll Header";
       PayrollLine: Record "Payroll Line";
       PayrollSetup: Record "HRPayroll Setup")
    var
        NetSalary: Decimal;
    begin
        // 🔹 1. Post G/L Components
        PostComponentGL(PayrollHeader, PayrollLine, PayrollSetup);

        // 🔹 2. Calculate Net Salary
        NetSalary := GetNetSalary(PayrollLine);

        // 🔹 3. Post Employee Entry (ONLY ONCE)
        CreateEmployeeLine(PayrollHeader, PayrollSetup, PayrollLine."Employee No.", NetSalary);
    end;

    local procedure PostComponentGL(PayrollHeader: Record "Payroll Header"; PayrollLine: Record "Payroll Line"; PayrollSetup: Record "HRPayroll Setup")
    var
        Detail: Record "Payroll Line Detail";
        Component: Record "Salary Component";
    begin
        Detail.SetRange("Payroll No.", PayrollLine."Payroll No.");
        Detail.SetRange("Employee No.", PayrollLine."Employee No.");

        if Detail.FindSet() then
            repeat
                if not Component.Get(Detail."Component Code") then
                    Error('Component not found');

                case Detail.Type of

                    // 🟢 Earnings → Expense (Debit)
                    Detail.Type::Earning:
                        begin
                            Component.TestField("Expense G/L");
                            CreateGLLine(
                                PayrollHeader,
                                PayrollSetup,
                                Component."Expense G/L",
                                Detail."Employee No.",
                                Detail.Amount,
                                Detail."Component Code");
                        end;

                    // 🔴 Deduction → Liability (Credit)
                    Detail.Type::Deduction:
                        begin
                            Component.TestField("Payable G/L");
                            CreateGLLine(
                                PayrollHeader,
                                PayrollSetup,
                                Component."Payable G/L",
                                 Detail."Employee No.",
                                -Detail.Amount,
                                Detail."Component Code");
                        end;

                    // 🔵 Employer Contribution → BOTH
                    Detail.Type::EmployerContribution:
                        begin
                            Component.TestField("Expense G/L");
                            Component.TestField("Payable G/L");
                            // Expense (Debit)
                            CreateGLLine(
                                PayrollHeader,
                                PayrollSetup,
                                Component."Expense G/L",
                                Detail."Employee No.",
                                Detail.Amount,
                                Detail."Component Code");

                            // Liability (Credit)
                            CreateGLLine(
                                PayrollHeader,
                                PayrollSetup,
                                Component."Payable G/L",
                                Detail."Employee No.",
                                -Detail.Amount,
                                Detail."Component Code");
                        end;

                end;

            until Detail.Next() = 0;
    end;

    local procedure CreateGLLine(PayrollHeader: Record "Payroll Header"; PayrollSetup: Record "HRPayroll Setup"; GLAccount: Code[20]; EmployeeNo: Code[20]; Amount: Decimal; Description: Text[50])
    var
        GenJnlLine: Record "Gen. Journal Line";
        LineNo: Integer;
    begin
        if Amount = 0 then
            exit;

        LineNo := GetNextLineNo(
            PayrollSetup."Journal Template Name",
            PayrollSetup."Journal Batch Name");

        GenJnlLine.Init();
        GenJnlLine.Validate("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.Validate("Journal Batch Name", PayrollSetup."Journal Batch Name");

        GenJnlLine."Line No." := LineNo;
        GenJnlLine."Posting Date" := PayrollHeader."Posting Date";
        GenJnlLine."Document No." := PayrollHeader."Salary Cycle Code";

        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
        GenJnlLine.Validate("Account No.", GLAccount);

        GenJnlLine.Description := Description;
        GenJnlLine.Validate(Amount, Amount);
        GenJnlLine."Source Type" := GenJnlLine."Source Type"::Employee;
        GenJnlLine."Source No." := EmployeeNo;
        GenJnlLine."Source Code" := 'PAYROLL';
        GenJnlLine.Insert();
    end;

    local procedure CreateEmployeeLine(
        PayrollHeader: Record "Payroll Header";
        PayrollSetup: Record "HRPayroll Setup";
        EmployeeNo: Code[20];
        NetSalary: Decimal)
    var
        GenJnlLine: Record "Gen. Journal Line";
        LineNo: Integer;
    begin
        if NetSalary = 0 then
            exit;

        LineNo := GetNextLineNo(
            PayrollSetup."Journal Template Name",
            PayrollSetup."Journal Batch Name");

        GenJnlLine.Init();
        GenJnlLine.Validate("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.Validate("Journal Batch Name", PayrollSetup."Journal Batch Name");

        GenJnlLine."Line No." := LineNo;
        GenJnlLine."Posting Date" := PayrollHeader."Posting Date";
        GenJnlLine."Document No." := PayrollHeader."Salary Cycle Code";

        // 🔹 Employee (Credit)
        GenJnlLine."Account Type" := GenJnlLine."Account Type"::Employee;
        GenJnlLine.Validate("Account No.", EmployeeNo);

        GenJnlLine.Description := 'Salary';
        GenJnlLine."Source Type" := GenJnlLine."Source Type"::Employee;
        GenJnlLine."Source No." := EmployeeNo;
        GenJnlLine."Source Code" := 'PAYROLL';
        GenJnlLine.Validate(Amount, -NetSalary);

        GenJnlLine.Insert();
    end;

    local procedure GetNetSalary(PayrollLine: Record "Payroll Line"): Decimal
    var
        Detail: Record "Payroll Line Detail";
        NetAmount: Decimal;
    begin
        Detail.SetRange("Payroll No.", PayrollLine."Payroll No.");
        Detail.SetRange("Employee No.", PayrollLine."Employee No.");

        if Detail.FindSet() then
            repeat
                case Detail.Type of
                    Detail.Type::Earning:
                        NetAmount += Detail.Amount;

                    Detail.Type::Deduction:
                        NetAmount -= Detail.Amount;

                    Detail.Type::EmployerContribution:
                        ; // ignore
                end;
            until Detail.Next() = 0;

        exit(NetAmount);
    end;

    local procedure GetNextLineNo(Template: Code[20]; Batch: Code[20]): Integer
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        GenJnlLine.SetRange("Journal Template Name", Template);
        GenJnlLine.SetRange("Journal Batch Name", Batch);

        if GenJnlLine.FindLast() then
            exit(GenJnlLine."Line No." + 10000)
        else
            exit(10000);
    end;

    local procedure GetLastEntries(var LastGLEntry: Integer; var LastEmpEntry: Integer)
    var
        GLEntry: Record "G/L Entry";
        EmpEntry: Record "Employee Ledger Entry";
    begin
        if GLEntry.FindLast() then
            LastGLEntry := GLEntry."Entry No.";

        if EmpEntry.FindLast() then
            LastEmpEntry := EmpEntry."Entry No.";
    end;

    local procedure InsertPayrollRegister(
PayrollHeader: Record "Payroll Header";
PayrollSetup: Record "HRPayroll Setup";
StartGLEntry: Integer;
StartEmpEntry: Integer)
    var
        Register: Record "Payroll Posting Register";
        GLEntry: Record "G/L Entry";
        EmpEntry: Record "Employee Ledger Entry";
        TotalGross: Decimal;
        TotalNet: Decimal;
    begin
        Register.Init();

        Register."Payroll No." := PayrollHeader."Payroll No.";
        Register."Posting Date" := PayrollHeader."Posting Date";
        Register."Posted By" := UserId();
        Register."Posting DateTime" := CurrentDateTime();
        Register."No. of Employees" := GetEmployeeCount(PayrollHeader."Payroll No.");


        // 🔥 Calculate totals
        GetPayrollTotals(PayrollHeader."Payroll No.", TotalGross, TotalNet);

        Register."Total Gross Amount" := TotalGross;
        Register."Total Net Amount" := TotalNet;


        // 🔷 G/L Range

        GLEntry.Reset();
        GLEntry.SetRange("Document No.", PayrollHeader."Salary Cycle Code");

        if GLEntry.FindFirst() then
            Register."G/L Entry From" := GLEntry."Entry No.";

        if GLEntry.FindLast() then
            Register."G/L Entry To" := GLEntry."Entry No.";


        // 🔷 Employee Range

        EmpEntry.Reset();
        EmpEntry.SetRange("Document No.", PayrollHeader."Salary Cycle Code");

        if EmpEntry.FindFirst() then
            Register."Employee Entry From" := EmpEntry."Entry No.";

        if EmpEntry.FindLast() then
            Register."Employee Entry To" := EmpEntry."Entry No.";


        Register."Journal Template Name" := PayrollSetup."Journal Template Name";
        Register."Journal Batch Name" := PayrollSetup."Journal Batch Name";

        Register.Insert();
    end;

    local procedure GetPayrollTotals(PayrollNo: Code[20]; var TotalGross: Decimal; var TotalNet: Decimal)
    var
        PayrollLine: Record "Payroll Line";
    begin
        TotalGross := 0;
        TotalNet := 0;

        PayrollLine.SetRange("Payroll No.", PayrollNo);

        if PayrollLine.FindSet() then
            repeat
                TotalGross += PayrollLine."Gross Salary";
                TotalNet += PayrollLine."Net Salary";
            until PayrollLine.Next() = 0;
    end;


    local procedure GetEmployeeCount(PayrollNo: Code[20]): Integer
    var
        Line: Record "Payroll Line";
    begin
        Line.SetRange("Payroll No.", PayrollNo);
        exit(Line.Count);
    end;

    local procedure PostJournalBatch(PayrollSetup: Record "HRPayroll Setup")
    var
        GenJnlLine: Record "Gen. Journal Line";
        GenJnlPostBatch: Codeunit "Gen. Jnl.-Post Batch";
    begin
        GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
        if not GenJnlLine.FindFirst() then
            Error(
                'No journal lines found for Template %1, Batch %2',
                PayrollSetup."Journal Template Name",
                PayrollSetup."Journal Batch Name");
        GenJnlPostBatch.Run(GenJnlLine);
    end;


}