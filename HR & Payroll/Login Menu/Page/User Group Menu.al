page 33066411 "User Group Menu Card"
{
    PageType = Card;
    SourceTable = "User Group Menu Header";
    ApplicationArea = all;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("User Group"; Rec."User Group") { }
                field(Description; Rec.Description) { }
                field("Menu Code"; Rec."Menu Code") { }
                field("Last Modified At"; Rec."Last Modified At") { Editable = false; }
            }

            part(MenuLines; "User Group Menu Subpage")
            {
                SubPageLink = "User Group" = field("User Group");
                ApplicationArea = all;
            }
        }

    }

    actions
    {
        area(Processing)
        {
            action(GetData)
            {
                ApplicationArea = all;

                PromotedCategory = Process;
                Promoted = true;
                trigger OnAction()
                var
                    UserGroupMenuLine: Record "User Group Menu Line";
                    UserGroupMenuLine1: Record "User Group Menu Line";
                begin

                    rec.TestField("User Group");
                    rec.TestField("Menu Code");
                    UserGroupMenuLine1.Reset();
                    UserGroupMenuLine1.SetRange("User Group", Rec."User Group");
                    UserGroupMenuLine1.SetRange("Menu Code", Rec."Menu Code");
                    if not UserGroupMenuLine1.FindFirst() then begin
                        UserGroupMenuLine.Init();
                        UserGroupMenuLine.Validate("User Group", rec."User Group");
                        UserGroupMenuLine.Validate("Menu Code", rec."Menu Code"); // ✅ Triggers OnValidate
                        UserGroupMenuLine.Insert();
                    end;
                    Clear(rec."Menu Code");
                end;

            }
        }
    }
}