page 33066395 "Leave Component List"
{
    PageType = List;
    SourceTable = "Leave Component";
    Caption = 'Leave Components';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Leave Component Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
                field("Paid"; Rec."Paid") { }
                field("Affects Salary"; Rec."Affects Salary") { }
                field("Deduction Type"; Rec."Deduction Type") { }
            }
        }
    }
}