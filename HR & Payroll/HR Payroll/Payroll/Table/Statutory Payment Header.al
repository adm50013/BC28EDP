table 33066387 "Statutory Payment Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Payment No."; Code[20]) { Editable = false; }
        field(2; "Posting Date"; Date) { }

        field(3; "Statutory Type"; Enum "Statutory Type") { } // PF / ESI

        field(4; "From Date"; Date) { Editable = false; }
        field(5; "To Date"; Date) { Editable = false; }

        field(6; "Total Employee Contribution"; Decimal) { Editable = false; }
        field(7; "Total Employer Contribution"; Decimal) { Editable = false; }
        field(8; "Total Amount"; Decimal) { Editable = false; }

        field(9; Status; Option)
        {
            OptionMembers = Open,Calculated,Posted;
            Editable = false;
        }

        field(10; "Document No."; Code[20]) { }

        field(11; "Bank Account"; Code[20])
        {
            TableRelation = "Bank Account";
        }
        field(14; "Statutory Cycle Code"; Code[20])
        {
            TableRelation = "Payroll Salary Cycle"."Cycle Code";
            trigger OnValidate()
            var
                PayrollSalaryCycleRec: Record "Payroll Salary Cycle";
            //PayrollLine: Record "Payroll Line";
            begin
                if PayrollSalaryCycleRec.Get("Statutory Cycle Code") then begin
                    Year := PayrollSalaryCycleRec.Year;
                    Month := PayrollSalaryCycleRec."Month No.";
                    "From Date" := PayrollSalaryCycleRec."Start Date";
                    "To Date" := PayrollSalaryCycleRec."End Date";
                end;
                // 🔥 Delete existing lines

            end;
        }
        field(15; Month; Integer) { }
        field(16; Year; Integer) { }
    }

    keys
    {
        key(PK; "Payment No.") { Clustered = true; }
    }
    trigger OnInsert()
    var
        NoSeriesMgt: Codeunit "No. Series";
        PayrollSetup: Record "HRPayroll Setup";
    begin
        "Posting Date" := WorkDate();
        if "Payment No." = '' then begin

            PayrollSetup.Get();
            PayrollSetup.TestField("Statutory Payment No Series");
            "Payment No." := NoSeriesMgt.GetNextNo(PayrollSetup."Statutory Payment No Series", WorkDate());
        end;
    end;

    trigger OnDelete()
    begin
        if Rec.Status = Rec.Status::Posted then
            Error('The document has already been posted.');
    end;

    trigger OnModify()
    begin
        if Rec.Status = Rec.Status::Posted then
            Error('The document has already been posted.');
    end;
}