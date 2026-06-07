table 33066382 "Leave Component"
{
    Caption = 'Leave Component';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            NotBlank = true;
        }

        field(2; "Description"; Text[100]) { }

        field(10; "Paid"; Boolean)
        {
            Caption = 'Paid Leave';
            trigger OnValidate()
            begin
                if Rec."Paid" then
                    Rec."Deduction Type" := Rec."Deduction Type"::None;
            end;
        }

        field(11; "Affects Salary"; Boolean)
        {
            Caption = 'Affects Salary';
        }

        field(12; "Deduction Type"; Enum "Leave Deduction Type")
        {
            Caption = 'Deduction Type';
        }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}