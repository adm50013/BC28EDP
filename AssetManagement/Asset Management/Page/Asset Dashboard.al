page 33066112 "Asset Dashboard"
{
    PageType = CardPart;
    SourceTable = "Asset Cue";
    ApplicationArea = All;
    Caption = 'Asset Overview';

    layout
    {
        area(content)
        {
            cuegroup(Assets)
            {
                field("Total Assets"; Rec."Total Assets")
                {
                    DrillDown = true;
                    trigger OnDrillDown()
                    var
                        Assign: Record "Asset Assignment";
                    begin
                        Page.Run(Page::"Asset Assignment List", Assign);
                    end;
                }

                field("Assigned Assets"; Rec."Assigned Assets")
                {
                    DrillDown = true;
                    trigger OnDrillDown()
                    var
                        Assign: Record "Asset Assignment";
                    begin
                        Assign.SetRange(Status, Assign.Status::Assigned);
                        Page.Run(Page::"Asset Assignment List", Assign);
                    end;
                }

                field("Deployed Assets"; Rec."Deployed Assets")
                {
                    DrillDown = true;
                    trigger OnDrillDown()
                    var
                        deploye: Record "Asset Deployment";
                    begin
                        Page.Run(Page::"Asset Deployment List", deploye);
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        LoadData();
    end;

    local procedure LoadData()
    var
        Assign: Record "Asset Assignment";
        Deploy: Record "Asset Deployment";
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec."Primary Key" := 1;

        Rec."Total Assets" := Assign.Count;

        Assign.SetRange(Status, Assign.Status::Assigned);
        Rec."Assigned Assets" := Assign.Count;

        Deploy.SetRange("Deployment Status", Deploy."Deployment Status"::Deployed);
        Rec."Deployed Assets" := Deploy.Count;

        Rec.Insert();
    end;
}