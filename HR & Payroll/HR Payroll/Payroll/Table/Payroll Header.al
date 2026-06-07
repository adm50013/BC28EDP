table 33066366 "Payroll Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Payroll No."; Code[20])
        {

        }
        field(3; "Salary Cycle Code"; Code[20])
        {
            TableRelation = "Payroll Salary Cycle"."Cycle Code";
            trigger OnValidate()
            var
                PayrollSalaryCycleRec: Record "Payroll Salary Cycle";
                PayrollLine: Record "Payroll Line";
            begin
                if PayrollSalaryCycleRec.Get("Salary Cycle Code") then begin
                    Year := PayrollSalaryCycleRec.Year;
                    Month := PayrollSalaryCycleRec."Month No.";
                    "Payroll Start Date" := PayrollSalaryCycleRec."Start Date";
                    "Payroll End Date" := PayrollSalaryCycleRec."End Date";
                end;
                // 🔥 Delete existing lines
                PayrollLine.Reset();
                PayrollLine.SetRange("Payroll No.", Rec."Payroll No.");

                if PayrollLine.FindFirst() then begin
                    if not Confirm('Salary cycle changed. Existing payroll lines will be deleted. Continue?') then
                        Error('Operation cancelled.');

                    PayrollLine.DeleteAll();
                end;
            end;
        }
        field(2; Month; Integer)
        {

        }
        field(6; Year; Integer)
        {

        }

        field(4; Status; Option)
        {
            OptionMembers = Open,Processing,Processed,Posted;
        }

        field(5; "Posting Date"; Date) { Editable = false; }
        field(10; "No. Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(11; "Payroll Start Date"; Date)
        {

        }
        field(12; "Payroll End Date"; Date)
        {

        }


    }

    keys
    {
        key(PK; "Payroll No.") { Clustered = true; }
        key(UniquePayroll; "Salary Cycle Code")
        {
            Unique = true;
        }
    }
    trigger OnInsert()
    var
        NoSeriesMgt: Codeunit "No. Series";
        PayrollSetup: Record "HRPayroll Setup";
    begin
        "Posting Date" := WorkDate();
        if "Payroll No." = '' then begin

            PayrollSetup.Get();
            PayrollSetup.TestField("Payroll No. Series");

            "No. Series" := PayrollSetup."Payroll No. Series";

            "Payroll No." :=
                NoSeriesMgt.GetNextNo(
                    PayrollSetup."Payroll No. Series",
                    WorkDate());
        end;
    end;

    trigger OnDelete()
    var
        PayrollLineRec: Record "Payroll Line";
    begin
        if Rec.Status = Rec.Status::Posted then
            Error('Posted payroll cannot be deleted.');
        if not Confirm('Payroll %1 will be permanently deleted along with all associated payroll lines. This action cannot be reversed. Do you want to continue?', false, Rec."Payroll No.")
then
            exit;
        PayrollLineRec.Reset();
        PayrollLineRec.SetRange("Payroll No.", Rec."Payroll No.");
        if PayrollLineRec.FindSet() then begin
            PayrollLineRec.DeleteAll();
        end;
    end;

}