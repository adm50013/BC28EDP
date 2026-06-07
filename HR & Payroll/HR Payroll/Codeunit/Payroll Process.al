codeunit 33066359 "Payroll Management CU"
{
    procedure ProcessPayroll(var PayrollHeader: Record "Payroll Header")
    var
        PayrollLine: Record "Payroll Line";
        PayrollVariableEntry: Record "Payroll Variable Entry";
        ProgressDialog: Dialog;
        TotalEmployees: Integer;
        CurrentEmployee: Integer;
    begin
        // 🔴 Block posted
        if PayrollHeader.Status = PayrollHeader.Status::Posted then
            Error('Payroll already posted. Cannot reprocess.');

        // 🔴 Confirm reprocess
        if PayrollHeader.Status = PayrollHeader.Status::Processed then
            if not Confirm('Reprocess will overwrite previous values. Continue?') then
                exit;

        // 🔴 Confirm no open entry exit in Payroll variable entry 
        PayrollVariableEntry.Reset();
        PayrollVariableEntry.SetRange("Salary Cycle Code", PayrollHeader."Salary Cycle Code");
        PayrollVariableEntry.SetFilter(Status, '<>%1', PayrollVariableEntry.Status::Posted);

        if PayrollVariableEntry.FindFirst() then
            Error(
                'Payroll Variable Entry for Salary Cycle %1 is not posted. Please post all variable entries before processing payroll.',
                PayrollHeader."Salary Cycle Code");
        // 🔴 Set Processing status (important)
        PayrollHeader.Status := PayrollHeader.Status::Processing;
        PayrollHeader.Modify();

        // 🔹 Get lines
        PayrollLine.Reset();
        PayrollLine.SetRange("Payroll No.", PayrollHeader."Payroll No.");

        if not PayrollLine.FindSet() then
            Error('No employees found in payroll.');
        TotalEmployees := PayrollLine.Count;
        CurrentEmployee := 0;
        ProgressDialog.Open(
            'Processing Payroll...\'
            + 'Salary Cycle : #1################\'
            + 'Employee     : #2################\'
            + 'Progress     : #3################');
        // 🔹 Process all employees
        repeat
            CurrentEmployee += 1;

            ProgressDialog.Update(1, PayrollHeader."Salary Cycle Code");
            ProgressDialog.Update(2, PayrollLine."Employee No.");
            ProgressDialog.Update(3, StrSubstNo('%1 of %2', CurrentEmployee, TotalEmployees));

            ProcessEmployee(PayrollHeader, PayrollLine);
        // ProcessEmployee(PayrollHeader, PayrollLine);
        until PayrollLine.Next() = 0;
        ProgressDialog.Close();
        // 🔹 Mark as processed
        PayrollHeader.Status := PayrollHeader.Status::Processed;
        PayrollHeader.Modify();
    end;

    local procedure ProcessEmployee(PayrollHeader: Record "Payroll Header"; var PayrollLine: Record "Payroll Line")
    var
        Employee: Record Employee;
        SalaryHeader: Record "Salary Structure Header";
        SalaryLine: Record "Salary Structure Line";
        PayrollDetail: Record "Payroll Line Detail";
        PayStruct: Record "Employee Pay Structure";
        PayLine: Record "Employee Pay Structure Line";
        //     SalaryComponant: Record "Salary Component";
        CompType: Option Earning,Deduction,EmployerContribution;

        ProcessedComp: Dictionary of [Code[20], Boolean];

        BasicAmount: Decimal;
        Amount: Decimal;
        Percentage: Decimal;
        Gross: Decimal;
        Deduction: Decimal;
        PaidDays: Decimal;
        PerDay: Decimal;
        PFEmployee: Decimal;
        PFEmployer: Decimal;
        ESIEmployee: Decimal;
        ESIEmployer: Decimal;
    begin

        // 🔹 Initialize
        Gross := 0;
        Deduction := 0;
        // 🔹 Get Employee
        if not Employee.Get(PayrollLine."Employee No.") then
            exit;
        // 🔹 Get Pay Structure
        if not GetLatestPayStructure(PayrollLine."Employee No.", PayrollHeader."Posting Date", PayStruct) then
            Error('No Pay Structure found for Employee %1', PayrollLine."Employee No.");

        // 🔹 Get Salary Structure
        if not SalaryHeader.Get(PayStruct."Structure Code") then
            Error('Employee Pay Structure %1 is not defined for Employee %2 (%3).', PayStruct."Structure Code", PayStruct."Employee No.", PayStruct.Name);
        // Calculate Attendance
        CalculateAttendance(Employee."No.", PayrollHeader."Payroll Start Date", PayrollHeader."Payroll End Date", PayrollLine);

        // 🔹 Get Basic
        BasicAmount := GetEmployeeBasicFromStruct(PayrollLine."Employee No.", PayrollHeader."Posting Date");

        if BasicAmount = 0 then
            Error('Basic salary not defined for employee %1', PayrollLine."Employee No.");
        // PaidDays := PayrollLine."Total Days" - PayrollLine."Absent Days";
        PaidDays := PayrollLine."Present Days" + PayrollLine."Weekly Off" + PayrollLine.Holiday + PayrollLine."Leave Days" + (PayrollLine."Half Days" / 2);

        if PaidDays = 0 then begin
            // Valid case → full absence
            Message('Employee %1 has 0 payable days. Salary will be 0.', PayrollLine."Employee No.");
        end;
        if PayrollLine."Total Days" = 0 then
            Error('Cannot calculate salary for Employee %1.\' + 'No working days found between %2 and %3.\' + 'Please check attendance, holidays, or weekly off setup.',
                PayrollLine."Employee No.",
                PayrollHeader."Payroll Start Date",
                PayrollHeader."Payroll End Date"
            );


        // PerDay := ROUND(BasicAmount / PayrollLine."Total Days", 0.01);
        // BasicAmount := Round(PerDay * PaidDays, 0.01);
        if PaidDays = PayrollLine."Total Days" then
            BasicAmount := BasicAmount
        else begin
            PerDay := BasicAmount / PayrollLine."Total Days";
            BasicAmount := ROUND(PerDay * PaidDays, 0.01);
        end;

        UpdatePFEligibility(PayrollLine."Employee No.", BasicAmount);

        // 🔹 Delete existing details
        PayrollDetail.Reset();
        PayrollDetail.SetRange("Payroll No.", PayrollLine."Payroll No.");
        PayrollDetail.SetRange("Employee No.", PayrollLine."Employee No.");
        PayrollDetail.DeleteAll();

        // =========================================================
        // 🔥 STEP 1: PROCESS EMPLOYEE COMPONENTS (OVERRIDE)
        // =========================================================

        PayLine.Reset();
        PayLine.SetRange("Employee No.", PayStruct."Employee No.");
        PayLine.SetRange("Effective Date", PayStruct."Effective Date");

        if PayLine.FindSet() then
            repeat
                PayLine.CalcFields("Calculation Type", "Default Value");

                case PayLine."Calculation Type" of

                    PayLine."Calculation Type"::Fixed:
                        begin
                            // 🔥 SPECIAL CASE: BASIC
                            if PayLine."Component Code" = 'BASIC' then
                                Amount := BasicAmount  // attendance-adjusted
                            else
                                Amount := PayLine.Amount;

                            Percentage := 0;
                        end;

                    PayLine."Calculation Type"::Percentage:
                        begin
                            Percentage := PayLine."Default Value";
                            Amount := ROUND((BasicAmount * Percentage) / 100, 0.01);
                        end;
                end;
                if Amount = 0 then
                    continue; // this tells go to next Payline without executing below
                InsertPayrollDetail(PayrollHeader, PayrollLine, PayLine."Component Code", Amount, Percentage);

                ProcessedComp.Add(PayLine."Component Code", true);
                CompType := GetComponentType(PayLine."Component Code");
                case CompType of

                    CompType::Earning:
                        Gross += Amount;

                    CompType::Deduction:
                        Deduction += Amount;

                    CompType::EmployerContribution:
                        ; // ignore

                end;
            until PayLine.Next() = 0;

        // ============================================================
        // 🔥  Variable Entry CALCULATION START
        // ============================================================     
        ApplyVariableEntries(PayrollHeader, PayrollLine, Gross, Deduction);
        // ============================================================
        // 🔥 PF CALCULATION START
        // ============================================================
        if Employee."PF Applicable" then begin
            CalculatePF(PayrollLine."Employee No.", BasicAmount, PFEmployee, PFEmployer);
            Deduction += PFEmployee;
        end
        else begin
            PFEmployee := 0;
            PFEmployer := 0;
        end;
        InsertPayrollDetail(PayrollHeader, PayrollLine, GetComponentCode("Statutory Type"::PF, "Contribution Type"::Employee), PFEmployee, 0);

        InsertPayrollDetail(PayrollHeader, PayrollLine, GetComponentCode("Statutory Type"::PF, "Contribution Type"::Employer), PFEmployer, 0);
        // ============================================================
        // 🔥 PF CALCULATION END
        // ============================================================

        // ============================================================
        // 🔥 ESI CALCULATION START
        // ============================================================
        if Employee."ESI Applicable" then Begin
            // if Gross <= 21000 then begin
            CalculateESI(Gross, ESIEmployee, ESIEmployer);
            Deduction += ESIEmployee;
            InsertPayrollDetail(PayrollHeader, PayrollLine, GetComponentCode("Statutory Type"::ESI, "Contribution Type"::Employee), ESIEmployee, 0);

            InsertPayrollDetail(PayrollHeader, PayrollLine, GetComponentCode("Statutory Type"::ESI, "Contribution Type"::Employer), ESIEmployer, 0);
        end;

        // ============================================================
        // 🔥 ESI CALCULATION END
        // ============================================================


        // =========================================================
        // 🔹 FINAL UPDATE
        // =========================================================
        PayrollLine.PaidDays := PaidDays;
        PayrollLine."Gross Salary" := Gross;
        PayrollLine."Total Deduction" := Deduction;
        PayrollLine."Net Salary" := Gross - Deduction;

        PayrollLine.Modify();
    end;

    local procedure ApplyVariableEntries(PayrollHeader: Record "Payroll Header"; PayrollLine: Record "Payroll Line"; var Gross: Decimal; var Deduction: Decimal)
    var
        VariableLedger: Record "Payroll Variable Ledger Entry";
    begin
        VariableLedger.SetRange("Salary Cycle Code", PayrollHeader."Salary Cycle Code");
        VariableLedger.SetRange("Employee No.", PayrollLine."Employee No.");
        if VariableLedger.FindSet() then
            repeat

                InsertPayrollDetail(PayrollHeader, PayrollLine, VariableLedger."Component Code", VariableLedger.Amount, 0);

                case VariableLedger.Type of

                    VariableLedger.Type::Earning:
                        Gross += VariableLedger.Amount;

                    VariableLedger.Type::Deduction:
                        Deduction += VariableLedger.Amount;
                end;

            until VariableLedger.Next() = 0;
    end;

    local procedure GetComponentType(ComponentCode: Code[20]): Option Earning,Deduction,EmployerContribution
    var
        Comp: Record "Salary Component";
    begin
        if Comp.Get(ComponentCode) then
            exit(Comp.Type);

        Error('Component %1 not defined', ComponentCode);
    end;

    local procedure GetComponentCode(StatType: Enum "Statutory Type"; ContribType: Enum "Contribution Type"): Code[20]
    var
        Comp: Record "Salary Component";
    begin
        Comp.SetRange("Statutory Type", StatType);
        Comp.SetRange("Contribution Type", ContribType);

        if Comp.FindFirst() then
            exit(Comp.Code);

        Error('Component not defined for %1 - %2', StatType, ContribType);
    end;

    local procedure GetEmployeeBasicFromStruct(EmployeeNo: Code[20]; AsOnDate: Date): Decimal
    var
        PayStruct: Record "Employee Pay Structure";
        PayLine: Record "Employee Pay Structure Line";
    begin
        // 🔹 Step 1: Get latest pay structure
        if not GetLatestPayStructure(EmployeeNo, AsOnDate, PayStruct) then
            Error('No Pay Structure found for Employee %1', EmployeeNo);

        // 🔹 Step 2: Find BASIC component
        PayLine.Reset();
        PayLine.SetRange("Employee No.", PayStruct."Employee No.");
        PayLine.SetRange("Effective Date", PayStruct."Effective Date");
        PayLine.SetRange("Component Code", 'BASIC'); // 🔴 You can improve this later

        if PayLine.FindFirst() then
            exit(PayLine.Amount);

        Error('Basic component not defined for Employee %1', EmployeeNo);
    end;


    local procedure InsertPayrollDetail(
    PayrollHeader: Record "Payroll Header";
    PayrollLine: Record "Payroll Line";
    ComponentCode: Code[20];
    Amount: Decimal;
    Percentage: Decimal)
    var
        Detail: Record "Payroll Line Detail";
        Comp: Record "Salary Component";
    begin
        if Amount = 0 then
            exit;

        Detail.Init();
        Detail."Payroll No." := PayrollHeader."Payroll No.";
        Detail.Validate("Payroll No.");
        Detail."Employee No." := PayrollLine."Employee No.";
        Detail."Component Code" := ComponentCode;
        Detail.Validate("Component Code");
        Detail.Amount := Amount;
        Detail.Percentage := Percentage;

        if not Comp.Get(ComponentCode) then
            Error('Component %1 not defined', ComponentCode);

        // 🔹 Base type (MOST IMPORTANT)
        Detail.Type := Comp.Type;

        // 🔹 Override for employer statutory
        if Comp."Contribution Type" = Comp."Contribution Type"::Employer then
            Detail.Type := Detail.Type::EmployerContribution;

        Detail.Insert(true);
    end;

    local procedure IsEarning(ComponentCode: Code[20]): Boolean
    var
        Comp: Record "Salary Component";
    begin
        if Comp.Get(ComponentCode) then
            exit(Comp.Type = Comp.Type::Earning);

        exit(true);
    end;

    local procedure GetLatestPayStructure(EmployeeNo: Code[20]; AsOnDate: Date; var PayStruct: Record "Employee Pay Structure"): Boolean
    var
        TempPayStruct: Record "Employee Pay Structure";
    begin
        TempPayStruct.Reset();
        TempPayStruct.SetRange("Employee No.", EmployeeNo);

        // 🔥 Filter by date (VERY IMPORTANT)
        TempPayStruct.SetFilter("Effective Date", '<=%1', AsOnDate);

        // 🔥 Get latest record
        if TempPayStruct.FindLast() then begin
            PayStruct := TempPayStruct;
            exit(true);
        end;

        exit(false);
    end;

    procedure InsertEmployeesToPayroll(var PayrollHeader: Record "Payroll Header")
    var
        Employee: Record Employee;
        PayrollLine: Record "Payroll Line";
    begin
        PayrollLine.Reset();
        PayrollLine.SetRange("Payroll No.", PayrollHeader."Payroll No.");
        if PayrollLine.FindFirst() then
            if not Confirm(
                'Existing payroll employee lines will be deleted and regenerated from the current active employee list. Any calculated payroll data may be lost. Do you want to continue?',
                false)
            then
                exit;

        PayrollLine.DeleteAll();
        // 🔹 Filter ACTIVE employees
        Employee.Reset();
        Employee.SetRange(Status, Employee.Status::Active);

        if Employee.FindSet() then
            repeat
                // 🔴 Skip if already exists
                PayrollLine.Reset();
                PayrollLine.SetRange("Payroll No.", PayrollHeader."Payroll No.");
                PayrollLine.SetRange("Employee No.", Employee."No.");

                if PayrollLine.FindFirst() then
                    continue;

                // 🔹 Insert line
                PayrollLine.Init();
                PayrollLine."Payroll No." := PayrollHeader."Payroll No.";
                PayrollLine."Employee No." := Employee."No.";

                PayrollLine.Insert();

            until Employee.Next() = 0;
    end;

    procedure RefreshEmployee(var PayStruct: Record "Employee Pay Structure")
    var
        SalaryLine: Record "Salary Structure Line";
        PayLine: Record "Employee Pay Structure Line";
    begin
        SalaryLine.SetRange("Structure Code", PayStruct."Structure Code");

        if SalaryLine.FindSet() then
            repeat
                SalaryLine.CalcFields("Calculation Type", Value);
                PayLine.Reset();
                PayLine.SetRange("Employee No.", PayStruct."Employee No.");
                PayLine.SetRange("Effective Date", PayStruct."Effective Date");
                PayLine.SetRange("Component Code", SalaryLine."Component Code");

                if PayLine.FindFirst() then begin
                    if not PayLine."Manual Override" then begin

                        case SalaryLine."Calculation Type" of

                            SalaryLine."Calculation Type"::Fixed:
                                begin

                                    PayLine.Amount := SalaryLine.Value;
                                end;

                            SalaryLine."Calculation Type"::Percentage:
                                begin
                                    PayLine.Amount := 0; // 🔥 IMPORTANT FIX
                                end;

                        end;

                        PayLine.Modify();
                    end;
                end
                else begin
                    // 🔹 Insert new component
                    PayLine.Init();
                    PayLine."Employee No." := PayStruct."Employee No.";
                    PayLine."Effective Date" := PayStruct."Effective Date";
                    PayLine."Component Code" := SalaryLine."Component Code";

                    if SalaryLine."Calculation Type" = SalaryLine."Calculation Type"::Fixed then
                        PayLine.Amount := SalaryLine.Value
                    else
                        PayLine.Amount := 0; // % components

                    PayLine."Manual Override" := false;

                    PayLine.Insert();
                end;

            until SalaryLine.Next() = 0;
    end;

    local procedure GetStatutoryPercent(StatType: Enum "Statutory Type"; ContribType: Enum "Contribution Type"): Decimal
    var
        Comp: Record "Salary Component";
    begin
        Comp.SetRange("Statutory Type", StatType);
        Comp.SetRange("Contribution Type", ContribType);

        if Comp.FindFirst() then begin
            if Comp."Calculation Type" <> Comp."Calculation Type"::Percentage then
                Error('%1 must be Percentage type', Comp.Code);

            exit(Comp."Default Value");
        end;

        Error('Component not defined for %1 - %2', StatType, ContribType);
    end;


    local procedure CalculatePF(
        EmployeeNo: Code[20];
        BasicAmount: Decimal;
        var PFEmployee: Decimal;
        var PFEmployer: Decimal)
    var
        Emp: Record Employee;
        PFBase: Decimal;
        PFEmployeePercent: Decimal;
        PFEmployerPercent: Decimal;
    begin
        PFEmployee := 0;
        PFEmployer := 0;

        if not Emp.Get(EmployeeNo) then
            exit;

        if not Emp."PF Applicable" then
            exit;

        // 🔹 PF Base
        if Emp."PF Override" = false then
            PFBase := BasicAmount
        else
            PFBase := Emp."PF Base Limit";

        // 🔹 Get % dynamically
        PFEmployeePercent :=
            GetStatutoryPercent("Statutory Type"::PF, "Contribution Type"::Employee);

        PFEmployerPercent :=
            GetStatutoryPercent("Statutory Type"::PF, "Contribution Type"::Employer);

        // 🔹 Apply VPF (only employee)
        PFEmployeePercent += Emp."VPF %";

        PFEmployee := Round(PFBase * PFEmployeePercent / 100, 0.01);
        PFEmployer := Round(PFBase * PFEmployerPercent / 100, 0.01);
    end;


    local procedure CalculateESI(GrossSalary: Decimal; var ESIEmployee: Decimal; var ESIEmployer: Decimal)
    var
        ESIEmployeePercent: Decimal;
        ESIEmployerPercent: Decimal;
    begin
        ESIEmployee := 0;
        ESIEmployer := 0;

        if GrossSalary > 21000 then
            exit;

        // 🔹 Get % dynamically
        ESIEmployeePercent :=
            GetStatutoryPercent("Statutory Type"::ESI, "Contribution Type"::Employee);

        ESIEmployerPercent :=
            GetStatutoryPercent("Statutory Type"::ESI, "Contribution Type"::Employer);

        ESIEmployee := Round(GrossSalary * ESIEmployeePercent / 100, 0.01);
        ESIEmployer := Round(GrossSalary * ESIEmployerPercent / 100, 0.01);
    end;

    local procedure UpdatePFEligibility(EmployeeNo: Code[20]; BasicAmount: Decimal)
    var
        Emp: Record Employee;
    begin
        if not Emp.Get(EmployeeNo) then
            exit;

        // 🔹 If already PF member → DO NOT disable
        if Emp."PF Applicable" then
            exit;

        // 🔹 Auto assign PF if Basic ≤ 15000
        if BasicAmount <= 15000 then begin
            Emp."PF Applicable" := true;
            Emp."PF Join Date" := Today;
            Emp."PF Auto Assigned" := true;
            Emp.Modify();
        end;
    end;

    procedure CalculateAttendance(EmployeeNo: Code[20]; FromDate: Date; ToDate: Date; var PayrollLine: Record "Payroll Line")
    var
        Attendance: Record "Employee Attendance";
    begin
        Attendance.SetRange("Employee No.", EmployeeNo);
        Attendance.SetRange("Date", FromDate, ToDate);

        if Attendance.FindSet() then begin
            PayrollLine."Total Days" := 0;
            PayrollLine."Present Days" := 0;
            PayrollLine."Absent Days" := 0;
            PayrollLine."Leave Days" := 0;
            PayrollLine."Half Days" := 0;
            PayrollLine.Holiday := 0;
            PayrollLine."Weekly Off" := 0;
            PayrollLine."Overtime Hours" := 0;

            repeat
                // 🔥 Count ONLY working days
                // if not (Attendance.Status in [Attendance.Status::Holiday, Attendance.Status::WeeklyOff]) then
                PayrollLine."Total Days" += 1;
                case Attendance.Status of
                    Attendance.Status::Present:
                        PayrollLine."Present Days" += 1;

                    Attendance.Status::Absent:
                        PayrollLine."Absent Days" += 1;

                    Attendance.Status::Leave:
                        PayrollLine."Leave Days" += 1;

                    Attendance.Status::HalfDay:
                        PayrollLine."Half Days" += 1;

                    Attendance.Status::Holiday:
                        PayrollLine.Holiday += 1;

                    Attendance.Status::WeeklyOff:
                        PayrollLine."Weekly Off" += 1;


                end;

                // 🔥 Overtime
                PayrollLine."Overtime Hours" += Attendance."Overtime Hours";

                // 🔥 Late
                if Attendance."Late Entry" then
                    PayrollLine."Late Count" += 1;

            until Attendance.Next() = 0;
        end;
    end;

    // ============================================================
    // 🔥 POSTING START
    // ============================================================

    // procedure PostPayroll(var PayrollHeader: Record "Payroll Header")
    // var
    //     PayrollLine: Record "Payroll Line";
    //     PayrollSetup: Record "HRPayroll Setup";
    //     StartGLEntry: Integer;
    //     StartEmpEntry: Integer;
    // begin
    //     if PayrollHeader.Status <> PayrollHeader.Status::Processed then
    //         Error('Payroll must be processed');

    //     if PayrollHeader.Status = PayrollHeader.Status::Posted then
    //         Error('Already posted');

    //     PayrollSetup.Get();

    //     ClearExistingJournal(PayrollHeader, PayrollSetup);

    //     PayrollLine.SetRange("Payroll No.", PayrollHeader."Payroll No.");

    //     if PayrollLine.FindSet() then
    //         repeat
    //             PostEmployee(PayrollHeader, PayrollLine, PayrollSetup);
    //         until PayrollLine.Next() = 0;

    //     // 🔹 Capture entry start
    //     GetLastEntries(StartGLEntry, StartEmpEntry);

    //     // 🔹 Post journal
    //     PostJournalBatch(PayrollSetup);

    //     // 🔹 Register
    //     InsertPayrollRegister(PayrollHeader, PayrollSetup, StartGLEntry, StartEmpEntry);

    //     PayrollHeader.Status := PayrollHeader.Status::Posted;
    //     PayrollHeader.Modify();
    // end;

    // local procedure PostEmployee(
    //     PayrollHeader: Record "Payroll Header";
    //     PayrollLine: Record "Payroll Line";
    //     PayrollSetup: Record "HRPayroll Setup")
    // var
    //     NetSalary: Decimal;
    // begin
    //     // 🔹 1. Post G/L Components
    //     PostComponentGL(PayrollHeader, PayrollLine, PayrollSetup);

    //     // 🔹 2. Calculate Net Salary
    //     NetSalary := GetNetSalary(PayrollLine);

    //     // 🔹 3. Post Employee Entry (ONLY ONCE)
    //     CreateEmployeeLine(
    //         PayrollHeader,
    //         PayrollSetup,
    //         PayrollLine."Employee No.",
    //         NetSalary);
    // end;

    // local procedure PostComponentGL(
    // PayrollHeader: Record "Payroll Header";
    // PayrollLine: Record "Payroll Line";
    // PayrollSetup: Record "HRPayroll Setup")
    // var
    //     Detail: Record "Payroll Line Detail";
    //     Component: Record "Salary Component";
    // begin
    //     Detail.SetRange("Payroll No.", PayrollLine."Payroll No.");
    //     Detail.SetRange("Employee No.", PayrollLine."Employee No.");

    //     if Detail.FindSet() then
    //         repeat
    //             if not Component.Get(Detail."Component Code") then
    //                 Error('Component not found');

    //             case Detail.Type of

    //                 // 🟢 Earnings → Expense (Debit)
    //                 Detail.Type::Earning:
    //                     CreateGLLine(
    //                         PayrollHeader,
    //                         PayrollSetup,
    //                         Component."Expense G/L",
    //                         Detail."Employee No.",
    //                         Detail.Amount,
    //                         Detail."Component Code");

    //                 // 🔴 Deduction → Liability (Credit)
    //                 Detail.Type::Deduction:
    //                     CreateGLLine(
    //                         PayrollHeader,
    //                         PayrollSetup,
    //                         Component."Payable G/L",
    //                          Detail."Employee No.",
    //                         -Detail.Amount,
    //                         Detail."Component Code");

    //                 // 🔵 Employer Contribution → BOTH
    //                 Detail.Type::EmployerContribution:
    //                     begin
    //                         // Expense (Debit)
    //                         CreateGLLine(
    //                             PayrollHeader,
    //                             PayrollSetup,
    //                             Component."Expense G/L",
    //                             Detail."Employee No.",
    //                             Detail.Amount,
    //                             Detail."Component Code");

    //                         // Liability (Credit)
    //                         CreateGLLine(
    //                             PayrollHeader,
    //                             PayrollSetup,
    //                             Component."Payable G/L",
    //                             Detail."Employee No.",
    //                             -Detail.Amount,
    //                             Detail."Component Code");
    //                     end;

    //             end;

    //         until Detail.Next() = 0;
    // end;

    // local procedure CreateGLLine(
    // PayrollHeader: Record "Payroll Header";
    // PayrollSetup: Record "HRPayroll Setup";
    // GLAccount: Code[20];
    // EmployeeNo: Code[20];
    // Amount: Decimal;
    // Description: Text[50])
    // var
    //     GenJnlLine: Record "Gen. Journal Line";
    //     LineNo: Integer;
    // begin
    //     if Amount = 0 then
    //         exit;

    //     LineNo := GetNextLineNo(
    //         PayrollSetup."Journal Template Name",
    //         PayrollSetup."Journal Batch Name");

    //     GenJnlLine.Init();
    //     GenJnlLine.Validate("Journal Template Name", PayrollSetup."Journal Template Name");
    //     GenJnlLine.Validate("Journal Batch Name", PayrollSetup."Journal Batch Name");

    //     GenJnlLine."Line No." := LineNo;
    //     GenJnlLine."Posting Date" := PayrollHeader."Posting Date";
    //     GenJnlLine."Document No." := PayrollHeader."Payroll No.";

    //     GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
    //     GenJnlLine.Validate("Account No.", GLAccount);

    //     GenJnlLine.Description := Description;
    //     GenJnlLine.Validate(Amount, Amount);
    //     GenJnlLine."Source Type" := GenJnlLine."Source Type"::Employee;
    //     GenJnlLine."Source No." := EmployeeNo;
    //     GenJnlLine."Source Code" := 'PAYROLL';
    //     GenJnlLine.Insert();
    // end;

    // local procedure CreateEmployeeLine(
    // PayrollHeader: Record "Payroll Header";
    // PayrollSetup: Record "HRPayroll Setup";
    // EmployeeNo: Code[20];
    // NetSalary: Decimal)
    // var
    //     GenJnlLine: Record "Gen. Journal Line";
    //     LineNo: Integer;
    // begin
    //     if NetSalary = 0 then
    //         exit;

    //     LineNo := GetNextLineNo(
    //         PayrollSetup."Journal Template Name",
    //         PayrollSetup."Journal Batch Name");

    //     GenJnlLine.Init();
    //     GenJnlLine.Validate("Journal Template Name", PayrollSetup."Journal Template Name");
    //     GenJnlLine.Validate("Journal Batch Name", PayrollSetup."Journal Batch Name");

    //     GenJnlLine."Line No." := LineNo;
    //     GenJnlLine."Posting Date" := PayrollHeader."Posting Date";
    //     GenJnlLine."Document No." := PayrollHeader."Payroll No.";

    //     // 🔹 Employee (Credit)
    //     GenJnlLine."Account Type" := GenJnlLine."Account Type"::Employee;
    //     GenJnlLine.Validate("Account No.", EmployeeNo);

    //     GenJnlLine.Description := 'Salary';
    //     GenJnlLine."Source Type" := GenJnlLine."Source Type"::Employee;
    //     GenJnlLine."Source No." := EmployeeNo;
    //     GenJnlLine."Source Code" := 'PAYROLL';
    //     GenJnlLine.Validate(Amount, -NetSalary);

    //     GenJnlLine.Insert();
    // end;

    // local procedure GetNetSalary(PayrollLine: Record "Payroll Line"): Decimal
    // var
    //     Detail: Record "Payroll Line Detail";
    //     NetAmount: Decimal;
    // begin
    //     Detail.SetRange("Payroll No.", PayrollLine."Payroll No.");
    //     Detail.SetRange("Employee No.", PayrollLine."Employee No.");

    //     if Detail.FindSet() then
    //         repeat
    //             case Detail.Type of
    //                 Detail.Type::Earning:
    //                     NetAmount += Detail.Amount;

    //                 Detail.Type::Deduction:
    //                     NetAmount -= Detail.Amount;

    //                 Detail.Type::EmployerContribution:
    //                     ; // ignore
    //             end;
    //         until Detail.Next() = 0;

    //     exit(NetAmount);
    // end;

    // local procedure GetNextLineNo(Template: Code[20]; Batch: Code[20]): Integer
    // var
    //     GenJnlLine: Record "Gen. Journal Line";
    // begin
    //     GenJnlLine.SetRange("Journal Template Name", Template);
    //     GenJnlLine.SetRange("Journal Batch Name", Batch);

    //     if GenJnlLine.FindLast() then
    //         exit(GenJnlLine."Line No." + 10000)
    //     else
    //         exit(10000);
    // end;

    // local procedure ClearExistingJournal(
    //     PayrollHeader: Record "Payroll Header";
    //     PayrollSetup: Record "HRPayroll Setup")
    // var
    //     GenJnlLine: Record "Gen. Journal Line";
    // begin
    //     GenJnlLine.Reset();
    //     GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
    //     GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
    //     GenJnlLine.SetRange("Document No.", PayrollHeader."Payroll No.");

    //     if GenJnlLine.FindFirst() then
    //         GenJnlLine.DeleteAll();
    // end;

    // local procedure GetLastEntries(var LastGLEntry: Integer; var LastEmpEntry: Integer)
    // var
    //     GLEntry: Record "G/L Entry";
    //     EmpEntry: Record "Employee Ledger Entry";
    // begin
    //     if GLEntry.FindLast() then
    //         LastGLEntry := GLEntry."Entry No.";

    //     if EmpEntry.FindLast() then
    //         LastEmpEntry := EmpEntry."Entry No.";
    // end;

    //     local procedure InsertPayrollRegister(
    //    PayrollHeader: Record "Payroll Header";
    //    PayrollSetup: Record "HRPayroll Setup";
    //    StartGLEntry: Integer;
    //    StartEmpEntry: Integer)
    //     var
    //         Register: Record "Payroll Posting Register";
    //         GLEntry: Record "G/L Entry";
    //         EmpEntry: Record "Employee Ledger Entry";
    //     begin
    //         Register.Init();

    //         Register."Payroll No." := PayrollHeader."Payroll No.";
    //         Register."Posting Date" := PayrollHeader."Posting Date";
    //         Register."Posted By" := UserId();
    //         Register."Posting DateTime" := CurrentDateTime();

    //         // 🔷 G/L Range
    //         if GLEntry.FindLast() then begin
    //             Register."G/L Entry From" := StartGLEntry + 1;
    //             Register."G/L Entry To" := GLEntry."Entry No.";
    //         end;

    //         // 🔷 Employee Range
    //         if EmpEntry.FindLast() then begin
    //             Register."Employee Entry From" := StartEmpEntry + 1;
    //             Register."Employee Entry To" := EmpEntry."Entry No.";
    //         end;

    //         Register."Journal Template Name" := PayrollSetup."Journal Template Name";
    //         Register."Journal Batch Name" := PayrollSetup."Journal Batch Name";

    //         Register.Insert();
    //     end;

    //     local procedure PostJournalBatch(PayrollSetup: Record "HRPayroll Setup")
    //     var
    //         GenJnlLine: Record "Gen. Journal Line";
    //         GenJnlPostBatch: Codeunit "Gen. Jnl.-Post Batch";
    //     begin
    //         GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
    //         GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
    //         if not GenJnlLine.FindFirst() then
    //             Error(
    //                 'No journal lines found for Template %1, Batch %2',
    //                 PayrollSetup."Journal Template Name",
    //                 PayrollSetup."Journal Batch Name");
    //         GenJnlPostBatch.Run(GenJnlLine);
    //     end;


}






