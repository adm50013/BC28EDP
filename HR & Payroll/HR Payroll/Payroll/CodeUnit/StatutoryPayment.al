codeunit 33066362 "Statutory Payment"
{

    procedure CalculateStatutoryPayment(var Header: Record "Statutory Payment Header")
    var
        PayrollLineDetail: Record "Payroll Line Detail";
        StatutoryLine: Record "Statutory Payment Line";

        LineNo: Integer;

        EmployeeTotal: Decimal;
        EmployerTotal: Decimal;
    begin

        Header.TestField("Statutory Cycle Code");
        Header.TestField("Statutory Type");

        // Delete existing lines
        StatutoryLine.Reset();
        StatutoryLine.SetRange("Payment No.", Header."Payment No.");
        if StatutoryLine.FindFirst() then begin
            if not Confirm(
                'Statutory payment lines have already been calculated. Recalculating will delete the existing lines and generate them again. Do you want to continue?',
                false)
            then
                exit;

            StatutoryLine.DeleteAll();
        end;


        EmployeeTotal := 0;
        EmployerTotal := 0;
        LineNo := 0;

        PayrollLineDetail.Reset();
        PayrollLineDetail.SetRange("Salary Cycle Code", Header."Statutory Cycle Code");
        PayrollLineDetail.SetRange("Statutory Type", Header."Statutory Type");
        if PayrollLineDetail.FindSet() then
            repeat

                LineNo += 10000;

                StatutoryLine.Init();
                StatutoryLine."Payment No." := Header."Payment No.";
                StatutoryLine."Line No." := LineNo;
                StatutoryLine."Employee No." := PayrollLineDetail."Employee No.";
                StatutoryLine."Payroll No." := PayrollLineDetail."Payroll No.";
                StatutoryLine."Component Code" := PayrollLineDetail."Component Code";
                StatutoryLine."Statutory Type" := PayrollLineDetail."Statutory Type";

                case PayrollLineDetail.Type of

                    PayrollLineDetail.Type::Deduction:
                        begin
                            StatutoryLine.Type :=
                                StatutoryLine.Type::Deduction;

                            EmployeeTotal += PayrollLineDetail.Amount;
                        end;

                    PayrollLineDetail.Type::EmployerContribution:
                        begin
                            StatutoryLine.Type :=
                                StatutoryLine.Type::EmployerContribution;

                            EmployerTotal += PayrollLineDetail.Amount;
                        end;
                end;

                StatutoryLine.Amount := PayrollLineDetail.Amount;

                StatutoryLine.Insert();

            until PayrollLineDetail.Next() = 0;

        Header."Total Employee Contribution" := EmployeeTotal;
        Header."Total Employer Contribution" := EmployerTotal;
        Header."Total Amount" :=
            EmployeeTotal + EmployerTotal;

        Header.Status := Header.Status::Calculated;
        Header.Modify();
    end;

    // procedure CalculateStatutoryPayment(var Header: Record "Statutory Payment Header")
    // var
    //     GLEntry: Record "G/L Entry";
    //     Comp: Record "Salary Component";
    //     Line: Record "Statutory Payment Line";

    //     EmployeeMap: Dictionary of [Code[20], Decimal];
    //     EmployerMap: Dictionary of [Code[20], Decimal];

    //     EmpNo: Code[20];
    //     Amount: Decimal;
    // begin
    //     // 🔹 Clear old lines
    //     Line.SetRange("Payment No.", Header."Payment No.");
    //     Line.DeleteAll();

    //     // 🔹 Loop G/L Entries
    //     GLEntry.SetRange("Document No.", Header."Statutory Cycle Code");

    //     if GLEntry.FindSet() then
    //         repeat

    //             Comp.Reset();
    //             Comp.SetRange("Payable G/L", GLEntry."G/L Account No.");
    //             Comp.SetRange("Statutory Type", Header."Statutory Type");

    //             if Comp.FindFirst() then begin

    //                 EmpNo := GLEntry."Source No.";
    //                 Amount := Abs(GLEntry.Amount);

    //                 AddToMap(EmployeeMap, EmpNo, Amount);

    //             end else begin

    //                 Comp.Reset();
    //                 Comp.SetRange("Expense G/L", GLEntry."G/L Account No.");
    //                 Comp.SetRange("Statutory Type", Header."Statutory Type");

    //                 if Comp.FindFirst() then begin

    //                     EmpNo := GLEntry."Source No.";
    //                     Amount := Abs(GLEntry.Amount);

    //                     AddToMap(EmployerMap, EmpNo, Amount);

    //                 end;
    //             end;

    //         until GLEntry.Next() = 0;

    // 🔹 Create Lines
    //    CreatePaymentLines(Header, EmployeeMap, EmployerMap);

    // 🔹 Update totals
    //     UpdateHeaderTotals(Header);
    //   end;

    // procedure PostStatutoryPayment(var Header: Record "Statutory Payment Header")
    // var
    //     GenJnlLine: Record "Gen. Journal Line";
    //     GenJnlPost: Codeunit "Gen. Jnl.-Post";
    //     PayrollSetup: Record "HRPayroll Setup";
    //     Comp: Record "Salary Component";
    //     LineNo: Integer;
    //     PayableGL: Code[20];
    // begin
    //     // 🔹 Validation
    //     if Header.Status <> Header.Status::Calculated then
    //         Error('Payment must be calculated before posting');

    //     Header.TestField("Bank Account");

    //     PayrollSetup.Get();

    //     // 🔹 Get Payable G/L (PF or ESI)
    //     Comp.SetRange("Statutory Type", Header."Statutory Type");
    //     Comp.SetRange("Contribution Type", Comp."Contribution Type"::Employee);

    //     if not Comp.FindFirst() then
    //         Error('Payable G/L not defined for %1', Header."Statutory Type");

    //     PayableGL := Comp."Payable G/L";

    //     // 🔹 Clear journal
    //     GenJnlLine.Reset();
    //     GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
    //     GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
    //     GenJnlLine.DeleteAll();

    //     LineNo := 10000;

    //     // 🔴 1. Debit Payable (clear liability)
    //     CreateJournalLine(
    //         GenJnlLine,
    //         PayrollSetup,
    //         LineNo,
    //         Header,
    //         PayableGL,
    //         Header."Total Amount"
    //     );

    //     LineNo += 10000;

    //     // 🔵 2. Credit Bank
    //     CreateBankLine(
    //         GenJnlLine,
    //         PayrollSetup,
    //         LineNo,
    //         Header,
    //         Header."Bank Account",
    //         -Header."Total Amount"
    //     );

    //     // 🔹 Post
    //     GenJnlPost.Run(GenJnlLine);

    //     // 🔹 Update status
    //     Header.Status := Header.Status::Posted;
    //     Header.Modify();

    //     Message('%1 payment posted successfully', Header."Statutory Type");
    // end;
    procedure PostStatutoryPayment(var Header: Record "Statutory Payment Header")
    var
        GenJnlLine: Record "Gen. Journal Line";
        GenJnlPost: Codeunit "Gen. Jnl.-Post";
        PayrollSetup: Record "HRPayroll Setup";
        Comp: Record "Salary Component";
        LineNo: Integer;
        PayableGL: Code[20];
        EmployeePayableGL: Code[20];
        EmployerPayableGL: Code[20];
    begin
        // 🔹 Validation
        if Header.Status <> Header.Status::Calculated then
            Error('Payment must be calculated before posting');

        Header.TestField("Bank Account");

        PayrollSetup.Get();

        // 🔹  Get Employee PF Payable:
        Comp.SetRange("Statutory Type", Header."Statutory Type");
        Comp.SetRange("Contribution Type", Comp."Contribution Type"::Employee);

        if not Comp.FindFirst() then
            Error('Payable G/L not defined for %1', Header."Statutory Type");

        EmployeePayableGL := Comp."Payable G/L";

        //Get Employer PF Payable:
        Clear(EmployerPayableGL);
        Comp.Reset();
        Comp.SetRange("Statutory Type", Header."Statutory Type");
        Comp.SetRange("Contribution Type", Comp."Contribution Type"::Employer);

        if Comp.FindFirst() then
            EmployerPayableGL := Comp."Payable G/L";


        // 🔹 Clear journal
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", PayrollSetup."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", PayrollSetup."Journal Batch Name");
        GenJnlLine.SetRange("Document No.", Header."Payment No.");
        GenJnlLine.DeleteAll();

        LineNo := 10000;
        if Header."Total Employee Contribution" <> 0 then
            // 🔴 1. Debit Employee Payable (clear liability)
            CreateJournalLine(
            GenJnlLine,
            PayrollSetup,
            LineNo,
            Header,
            EmployeePayableGL,
            Header."Total Employee Contribution"
        );


        if Header."Total Employer Contribution" <> 0 then begin
            LineNo += 10000;
            // 🔴 1. Debit Employer Payable (clear liability)
            if EmployerPayableGL = '' then
                Error(
                    'Employer payable G/L is not defined for statutory type %1.',
                    Header."Statutory Type");
            CreateJournalLine(
            GenJnlLine,
            PayrollSetup,
            LineNo,
            Header,
            EmployerPayableGL,
            Header."Total Employer Contribution"
        );
        end;


        LineNo += 10000;



        // 🔵 2. Credit Bank
        CreateBankLine(
            GenJnlLine,
            PayrollSetup,
            LineNo,
            Header,
            Header."Bank Account",
            -Header."Total Amount"
        );

        // 🔹 Post
        GenJnlPost.Run(GenJnlLine);

        // 🔹 Update status
        Header.Status := Header.Status::Posted;
        Header.Modify();

        Message('%1 payment posted successfully', Header."Statutory Type");
    end;

    local procedure CreateJournalLine(
        var GenJnlLine: Record "Gen. Journal Line";
        PayrollSetup: Record "HRPayroll Setup";
        LineNo: Integer;
        Header: Record "Statutory Payment Header";
        GLAccount: Code[20];
        Amount: Decimal)
    begin
        GenJnlLine.Init();

        GenJnlLine."Journal Template Name" := PayrollSetup."Journal Template Name";
        GenJnlLine."Journal Batch Name" := PayrollSetup."Journal Batch Name";
        GenJnlLine."Line No." := LineNo;

        GenJnlLine."Posting Date" := Header."Posting Date";
        GenJnlLine."Document No." := Header."Payment No.";
        GenJnlLine.Description :=
            StrSubstNo(
                '%1 Payment - %2',
                Format(Header."Statutory Type"),
                Header."Statutory Cycle Code");
        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
        GenJnlLine."Account No." := GLAccount;

        GenJnlLine.Amount := Amount;

        GenJnlLine.Insert();
    end;

    local procedure CreateBankLine(
        var GenJnlLine: Record "Gen. Journal Line";
        PayrollSetup: Record "HRPayroll Setup";
        LineNo: Integer;
        Header: Record "Statutory Payment Header";
        BankAccount: Code[20];
        Amount: Decimal)
    begin
        GenJnlLine.Init();

        GenJnlLine."Journal Template Name" := PayrollSetup."Journal Template Name";
        GenJnlLine."Journal Batch Name" := PayrollSetup."Journal Batch Name";
        GenJnlLine."Line No." := LineNo;

        GenJnlLine."Posting Date" := Header."Posting Date";
        GenJnlLine."Document No." := Header."Payment No.";
        GenJnlLine.Description :=
    StrSubstNo(
        '%1 Payment - %2',
        Format(Header."Statutory Type"),
        Header."Statutory Cycle Code");

        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"Bank Account";
        GenJnlLine."Account No." := BankAccount;

        GenJnlLine.Amount := Amount;

        GenJnlLine.Insert();
    end;

    // local procedure CreatePaymentLines(
    // var Header: Record "Statutory Payment Header";
    // EmployeeMap: Dictionary of [Code[20], Decimal];
    // EmployerMap: Dictionary of [Code[20], Decimal])
    // var
    //     Line: Record "Statutory Payment Line";
    //     EmpNo: Code[20];
    //     EmpAmt: Decimal;
    //     EmprAmt: Decimal;
    // begin
    //     foreach EmpNo in EmployeeMap.Keys do begin

    //         EmployeeMap.Get(EmpNo, EmpAmt);

    //         if not EmployerMap.Get(EmpNo, EmprAmt) then
    //             EmprAmt := 0;

    //         Line.Init();
    //         Line."Payment No." := Header."Payment No.";
    //         Line."Employee No." := EmpNo;
    //         Line."Employee Contribution" := EmpAmt;
    //         Line."Employer Contribution" := EmprAmt;
    //         Line.Total := EmpAmt + EmprAmt;
    //         Line.Insert();
    //     end;
    // end;


    // local procedure UpdateHeaderTotals(var Header: Record "Statutory Payment Header")
    // var
    //     Line: Record "Statutory Payment Line";
    // begin
    //     Line.SetRange("Payment No.", Header."Payment No.");

    //     if Line.FindSet() then
    //         repeat
    //             Header."Total Employee Contribution" += Line."Employee Contribution";
    //             Header."Total Employer Contribution" += Line."Employer Contribution";
    //         until Line.Next() = 0;

    //     Header."Total Amount" :=
    //         Header."Total Employee Contribution" +
    //         Header."Total Employer Contribution";

    //     Header.Status := Header.Status::Calculated;

    //     Header.Modify();
    // end;

    local procedure GetComponentByGL(GLAccount: Code[20]; var Comp: Record "Salary Component"): Boolean
    begin
        // Message('Checking GL %1', GLAccount);
        Comp.Reset();
        Comp.SetRange("Payable G/L", GLAccount);
        if Comp.FindFirst() then begin
            //  Message(' Payable Found Component %1', Comp.Code);
            exit(true);
        end;

        Comp.Reset();
        Comp.SetRange("Expense G/L", GLAccount);
        if Comp.FindFirst() then begin
            //  Message('Expense Found Component %1', Comp.Code);
            exit(true);
        end;


        exit(false);
    end;

    local procedure AddToMap(var Map: Dictionary of [Code[20], Decimal]; EmpNo: Code[20]; Value: Decimal)
    var
        Existing: Decimal;
    begin
        if Map.Get(EmpNo, Existing) then begin
            Map.Remove(EmpNo);
            Map.Add(EmpNo, Existing + Value);
        end else begin
            Map.Add(EmpNo, Value);
        end;
    end;
}
