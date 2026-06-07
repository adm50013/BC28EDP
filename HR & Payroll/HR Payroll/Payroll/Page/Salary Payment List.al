page 33066420 "Salary Payment List"
{
    PageType = List;
    SourceTable = "Salary Payment Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Salary Payment Card";


    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Payment No."; Rec."Payment No.") { }
                field("Salary Cycle Code"; Rec."Salary Cycle Code") { }
                field("Posting Date"; Rec."Posting Date") { }
                field("Bank Account No."; Rec."Bank Account No.") { }
                field("Total Employees"; Rec."Total Employees") { }
                field("Total Amount"; Rec."Total Amount") { }
                field(Status; Rec.Status) { }
            }
        }
    }
}