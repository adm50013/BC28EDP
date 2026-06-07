page 33066371 "Salary Structure List"
{
    PageType = List;
    SourceTable = "Salary Structure Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Salary Structure Card";
    Caption = 'Salary Structures';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Code; Rec.Code) { }
                field(Description; Rec.Description) { }
            }
        }
    }
}