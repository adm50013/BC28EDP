page 33066127 "Material Issue List"
{
    PageType = List;
    SourceTable = "Material Issue Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Material Issue Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field("Indent No."; Rec."Indent No.") { }
                field("Issue Date"; Rec."Issue Date") { }
                field("Issued To"; Rec."Issued To") { }
                field("Status"; Rec."Status") { }
            }
        }
    }
}