page 33066132 "Purchase Indent List"
{
    PageType = List;
    SourceTable = "Purchase Indent Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Purchase Indent Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field("Date"; Rec."Date") { }
                field("Indent No."; Rec."Indent No.") { }
                field("Status"; Rec."Status") { }
            }
        }
    }
}