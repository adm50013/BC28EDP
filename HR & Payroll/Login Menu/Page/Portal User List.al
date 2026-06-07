page 33066404 "Portal Users List"
{
    PageType = List;
    SourceTable = "Portal Users";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Portal Users';

    CardPageId = "Portal Users Card";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Portal Type"; Rec."Portal Type")
                {
                    ApplicationArea = All;
                }
                field("Login ID"; Rec."Login ID")
                {
                    ApplicationArea = All;
                }



                field("Emp Name"; Rec."Emp Name")
                {
                    ApplicationArea = All;
                }

                field("Student Name"; Rec."Student Name")
                {
                    ApplicationArea = All;
                }

                field("User Group"; Rec."User Group")
                {
                    ApplicationArea = All;
                }

                field("Block User"; Rec."Block User")
                {
                    ApplicationArea = All;
                }

                field("Login Time"; Rec."Login Time")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}