page 33066421 "Salary Payment Subform"
{
    PageType = ListPart;
    SourceTable = "Salary Payment Line";
    ApplicationArea = All;
    Editable = false;
    DeleteAllowed = false;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { }
                field("Employee Name"; Rec."Employee Name") { }
                field("Bank Account No."; Rec."Bank Account No.") { }
                field(IFSC; Rec.IFSC) { }
                field("Net Salary"; Rec."Net Salary") { }
                field(Paid; Rec.Paid) { Editable = false; }
                field("Employee Ledger Entry No."; Rec."Employee Ledger Entry No.") { }
            }
        }
    }
}