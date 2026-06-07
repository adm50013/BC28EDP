page 33066111 "Asset Assignment List"
{
    PageType = List;
    SourceTable = "Asset Assignment";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("FA No."; Rec."FA No.") { }
                field("FA Description"; Rec."FA Description") { }
                field("Item No"; Rec."Item No") { }
                field("Employee No."; Rec."Employee No.") { }
                field("Employee Name"; Rec."Employee Name") { }
                field(Department; Rec.Department) { }
                field("Indent No."; Rec."Indent No.") { }
                field("Issue No"; Rec."Issue No") { }
                field("Assigned Date"; Rec."Assigned Date") { }
                field("Returned Date"; Rec."Returned Date") { }
                field("Status"; Rec."Status")
                {
                    Style = Strong;
                    StyleExpr = AssignStatusStyle;
                }
                field("Deployment Status"; Rec."Deployment Status")
                {
                    Style = Strong;
                    StyleExpr = DeployStatusStyle;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Deploy")
            {
                ApplicationArea = All;
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()
                var
                    Deploy: Record "Asset Deployment";
                    DeployPage: Page "Deploy Asset Card";
                begin
                    // 🔥 Allow only assigned assets
                    if Rec.Status <> Rec.Status::Assigned then
                        Error('Only assigned assets can be deployed.');
                    if Rec."Deployment Status" <> Rec."Deployment Status"::Pending then
                        Error('Asset is already deployed.');
                    Deploy.Init();
                    Deploy."FA No." := Rec."FA No.";
                    Deploy.Description := Rec."FA Description";
                    Deploy."Item No." := Rec."Item No";
                    Deploy."Assigned To" := Rec."Employee No.";
                    Deploy.Department := Rec.Department;
                    Deploy."Indent No" := Rec."Indent No.";
                    Deploy."Issue No" := Rec."Issue No";
                    Deploy."Deployment Status" := Deploy."Deployment Status"::Pending;
                    // 🔥 IMPORTANT: Insert before opening page
                    Deploy.Insert(true);
                    Commit();
                    // 🔥 Open page with this record
                    DeployPage.SetRecord(Deploy);
                    DeployPage.RunModal();
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin

        // 🔹 Assignment Status
        case Rec.Status of
            Rec.Status::Assigned:
                AssignStatusStyle := 'Favorable';   // 🟢 Green

            Rec.Status::Returned:
                AssignStatusStyle := 'Standard';    // 🔵 Neutral

            Rec.Status::Transferred:
                AssignStatusStyle := 'Ambiguous';   // 🟡 Yellow
        end;

        // 🔹 Deployment Status
        case Rec."Deployment Status" of
            Rec."Deployment Status"::Pending:
                DeployStatusStyle := 'Unfavorable'; // 🔴 Red

            Rec."Deployment Status"::Deployed:
                DeployStatusStyle := 'Favorable';   // 🟢 Green
        end;

    end;

    var
        DeployStatusStyle: Text;
        AssignStatusStyle: Text;
}