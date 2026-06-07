codeunit 33066114 "Item Journal Post Mgt"
{
    SingleInstance = true;

    procedure SetHideConfirm(Value: Boolean)
    begin
        HideConfirm := Value;
    end;

    procedure GetHideConfirm(): Boolean
    begin
        exit(HideConfirm);
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post", 'OnBeforeCode', '', false, false)]
    local procedure OnBeforeItemJnlPost(var ItemJournalLine: Record "Item Journal Line"; var HideDialog: Boolean; var SuppressCommit: Boolean; var IsHandled: Boolean)
    var
        ItemJnlPostMgt: Codeunit "Item Journal Post Mgt";
    begin
        if ItemJnlPostMgt.GetHideConfirm() then
            HideDialog := true;
    end;

    var
        HideConfirm: Boolean;

}

