report 33066359 "Copy Variable Entries"
{
    ProcessingOnly = true;
    ApplicationArea = all;
    UsageCategory = Documents;
    dataset
    {
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(SourceSalaryCycle; SourceSalaryCycle)
                    {
                        Caption = 'Source Salary Cycle';

                        TableRelation = "Payroll Salary Cycle"."Cycle Code";
                    }

                    field(SourceComponentCode; SourceComponentCode)
                    {
                        Caption = 'Source Component';

                        TableRelation = "Salary Component".Code;
                    }
                }
            }
        }
    }

    var
        SourceSalaryCycle: Code[20];
        SourceComponentCode: Code[20];

        TargetSalaryCycle: Code[20];
        TargetComponentCode: Code[20];

    trigger OnPostReport()
    var
        SourceLine: Record "Payroll Variable Entry Line";
        TargetLine: Record "Payroll Variable Entry Line";
    begin
        if SourceSalaryCycle = '' then
            Error('Source Salary Cycle is required.');

        if SourceComponentCode = '' then
            Error('Source Component Code is required.');

        if (SourceSalaryCycle = TargetSalaryCycle) and
           (SourceComponentCode = TargetComponentCode) then
            Error('Source and Target cannot be the same.');

        TargetLine.SetRange(Code, TargetSalaryCycle);
        TargetLine.SetRange("Componant Code", TargetComponentCode);

        if TargetLine.FindFirst() then
            if Confirm(
                'Existing records found. Delete and replace?',
                false)
            then
                TargetLine.DeleteAll()
            else
                exit;

        SourceLine.SetRange(Code, SourceSalaryCycle);
        SourceLine.SetRange("Componant Code", SourceComponentCode);

        if SourceLine.FindSet() then
            repeat
                TargetLine.Init();
                TargetLine.Code := TargetSalaryCycle;
                TargetLine."Componant Code" := TargetComponentCode;
                TargetLine."Employee No." := SourceLine."Employee No.";
                TargetLine.Amount := SourceLine.Amount;
                TargetLine.Insert(true);
            until SourceLine.Next() = 0;

        Message('Entries copied successfully.');
    end;

    procedure SetTargetDocument(SalaryCycleCode: Code[20]; ComponentCode: Code[20])
    begin
        TargetSalaryCycle := SalaryCycleCode;
        TargetComponentCode := ComponentCode;
    end;
}