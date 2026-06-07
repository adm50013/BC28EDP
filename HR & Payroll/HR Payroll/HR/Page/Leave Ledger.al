page 33066399 "Leave Ledger Entries"
{
    PageType = List;
    SourceTable = "Leave Ledger";
    Caption = 'Leave Ledger Entries';
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Employee No."; Rec."Employee No.") { }
                field("Employee Name"; Rec."Employee Name") { }
                field("Leave Type"; Rec."Leave Type") { }
                field("Leave Type Description"; Rec."Leave Type Description") { }
                field("Posting Date"; Rec."Posting Date") { }
                field("Entry Type"; Rec."Entry Type") { }
                field("No. of Days"; Rec."No. of Days") { }
                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }
                field("Document No."; Rec."Document No.") { }
            }
        }
    }
}