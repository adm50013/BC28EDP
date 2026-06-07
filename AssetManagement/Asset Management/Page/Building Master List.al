page 33066118 "Building Master List"
{
    PageType = List;
    SourceTable = "Building Master";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Building Master';
    CardPageId = "Building Master Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                // field("Campus Code"; Rec."Campus Code")
                // {
                //     ApplicationArea = All;
                // }
                field("Building Code"; Rec."Building Code")
                {
                    ApplicationArea = All;
                }
                field("Building Name"; Rec."Building Name")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}