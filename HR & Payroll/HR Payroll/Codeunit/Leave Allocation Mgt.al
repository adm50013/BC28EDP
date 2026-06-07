codeunit 33066361 "Leave Allocation Mgt"
{
    procedure GenerateLeaveAllocation(YearStartDate: Date)
    var
        Employee: Record Employee;
        LeaveGroupLine: Record "Leave Group Line";
    begin
        Employee.SetRange(Status, Employee.Status::Active);

        if Employee.FindSet() then
            repeat
                AllocateForEmployee(Employee, YearStartDate);
            until Employee.Next() = 0;

        Message('Leave allocation completed');
    end;

    local procedure AllocateForEmployee(Employee: Record Employee; YearStartDate: Date)
    var
        LeaveGroupLine: Record "Leave Group Line";
    begin
        if Employee."Leave Group Code" = '' then
            exit;

        LeaveGroupLine.SetRange("Leave Group Code", Employee."Leave Group Code");

        if LeaveGroupLine.FindSet() then
            repeat
                if not AlreadyAllocated(Employee."No.", LeaveGroupLine."Leave Type", YearStartDate) then
                    InsertLeaveLedger(
                        Employee."No.",
                        LeaveGroupLine."Leave Type",
                        LeaveGroupLine."Max Days",
                        Enum::"Leave Entry Type"::Allocation,
                        YearStartDate,
                        'ALLOC-' + Format(YearStartDate),
                        0D,
                        0D
                    );

            until LeaveGroupLine.Next() = 0;
    end;

    local procedure AlreadyAllocated(EmployeeNo: Code[20]; LeaveType: Code[20]; PostingDate: Date): Boolean
    var
        Ledger: Record "Leave Ledger";
    begin
        Ledger.SetRange("Employee No.", EmployeeNo);
        Ledger.SetRange("Leave Type", LeaveType);
        Ledger.SetRange("Posting Date", PostingDate);
        Ledger.SetRange("Entry Type", Ledger."Entry Type"::Allocation);

        exit(Ledger.FindFirst());
    end;

    procedure InsertLeaveLedger(EmployeeNo: Code[20]; LeaveType: Code[20]; Days: Decimal; EntryType: Enum "Leave Entry Type"; PostingDate: Date; DocumentNo: Code[20];
    FromDate: Date;
    ToDate: Date)
    var
        Ledger: Record "Leave Ledger";
    begin
        Ledger.Init();
        Ledger.Validate("Employee No.", EmployeeNo);
        Ledger.Validate("Leave Type", LeaveType);
        Ledger."Posting Date" := PostingDate;
        Ledger."Entry Type" := EntryType;
        Ledger."No. of Days" := Days;
        // 🔹 New fields
        Ledger."Document No." := DocumentNo;
        Ledger."From Date" := FromDate;
        Ledger."To Date" := ToDate;
        Ledger.Insert();
    end;


    procedure GetLeaveBalance(EmployeeNo: Code[20]; LeaveType: Code[20]): Decimal
    var
        Ledger: Record "Leave Ledger";
        Balance: Decimal;
    begin
        Ledger.SetRange("Employee No.", EmployeeNo);
        Ledger.SetRange("Leave Type", LeaveType);

        if Ledger.FindSet() then
            repeat
                if Ledger."Entry Type" = Ledger."Entry Type"::Allocation then
                    Balance += Ledger."No. of Days"
                else
                    Balance -= Ledger."No. of Days";
            until Ledger.Next() = 0;

        exit(Balance);
    end;

    procedure ConsumeLeave(EmployeeNo: Code[20]; LeaveType: Code[20]; Days: Decimal; ApproveDate: Date; EntryNo: Code[20]; FromDate: Date; ToDate: Date)
    begin
        InsertLeaveLedger(
            EmployeeNo,
            LeaveType,
            Days,
            Enum::"Leave Entry Type"::Consumption,
            ApproveDate,
            EntryNo,
            FromDate,
            ToDate

        );
    end;
}