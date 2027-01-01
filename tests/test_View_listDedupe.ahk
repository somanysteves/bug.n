/*
  Tests for the view-list de-duplication helpers (src/View.ahk) and
  Manager__restoredViewList (src/Manager.ahk).

  Every entry in View_#m_#v_wndIds is a tile slot. A repeated window id
  reserves slots the window can't fill, so they show as blank tiles, and a
  restart used to reload the repeats as-is.
*/

class TestViewListDedupe
{
  Remove_DropsAdjacentCopies()
  {
    result := View_listRemove("0xa;0x30896;0x30896;0xb;", "0x30896")
    Yunit.Assert(result = "0xa;0xb;", "got '" . result . "'")
  }

  Remove_LeavesLongerIdContainingTheTarget()
  {
    result := View_listRemove("0x130896;0x30896;", "0x30896")
    Yunit.Assert(result = "0x130896;", "got '" . result . "'")
  }

  Unique_KeepsFirstOccurrenceOrder()
  {
    result := View_listUnique("0xa;0xb;0xa;0xc;0xb;")
    Yunit.Assert(result = "0xa;0xb;0xc;", "got '" . result . "'")
  }

  PrependWindow_DoesNotDuplicate()
  {
    Global
    View_#9_#1_wndIds := "0xa;0xb;"
    View_prependWindow(9, 1, "0xb")
    Yunit.Assert(View_#9_#1_wndIds = "0xb;0xa;", "got '" . View_#9_#1_wndIds . "'")
    View_#9_#1_wndIds := ""
  }

  ;; The corrupted list from the field: three windows repeated, plus a
  ;; monitor-2 entry and a window that no longer exists.
  RestoredViewList_DropsRepeatsOtherMonitorAndDead()
  {
    Global
    Window_#0x3f003a_monitor := 1
    Window_#0x30896_monitor  := 1
    Window_#0x2110e2_monitor := 1
    Window_#0xd81124_monitor := 2
    saved := "0x3f003a;0x2110e2;0x3f003a;0x30896;0x30896;0xd81124;0xdead;0x2110e2;0x3f003a;0x30896;"
    candidates := "0x3f003a;0x30896;0x2110e2;0xd81124;"
    result := Manager__restoredViewList(saved, candidates, 1)
    Yunit.Assert(result = "0x3f003a;0x2110e2;0x30896;", "got '" . result . "'")
  }

  ;; A window saved as monitor 2 but listed only on monitor 1 moves to
  ;; monitor 1 with its tags rebuilt, rather than dropping out of every view.
  RestoreViewLists_AdoptsWindowListedOnlyOnOtherMonitor()
  {
    Global
    Local saved, before
    before := Manager_managedWndIds
    Manager_managedWndIds := "0x51;0x52;"
    Window_#0x51_monitor := 1
    Window_#0x52_monitor := 2
    Window_#0x52_tags := 1
    Monitor_#1_aView_#1 := 9
    saved := [{m: 1, v: 1, ids: "0x51;0x52;"}, {m: 1, v: 3, ids: "0x52;"}, {m: 2, v: 1, ids: "0x51;"}]
    Manager__restoreViewLists(saved, "0x51;0x52;")
    Manager_managedWndIds := before
    Yunit.Assert(View_#1_#1_wndIds = "0x51;0x52;", "m1v1 '" . View_#1_#1_wndIds . "'")
    Yunit.Assert(View_#1_#3_wndIds = "0x52;", "m1v3 '" . View_#1_#3_wndIds . "'")
    Yunit.Assert(View_#2_#1_wndIds = "", "m2v1 '" . View_#2_#1_wndIds . "'")
    Yunit.Assert(Window_#0x52_monitor = 1 And Window_#0x52_tags = 5, "monitor " . Window_#0x52_monitor . " tags " . Window_#0x52_tags)
    View_#1_#1_wndIds := View_#1_#3_wndIds := View_#2_#1_wndIds := ""
    Monitor_#1_aView_#1 := ""
  }

  ;; Visible from its old monitor's active view, the adopted window must follow
  ;; the new monitor's: hidden when only an inactive view lists it, shown when
  ;; the active one does.
  RestoreViewLists_AdoptedWindowMatchesNewMonitorActiveView()
  {
    Global
    Local saved, before, realHwnd, hiddenAfter, shownAfter
    before := Manager_managedWndIds
    Gui, LDAdopt:New, +HwndrealHwnd
    Gui, LDAdopt:Show, NoActivate w10 h10
    Manager_managedWndIds := realHwnd . ";"
    Window_#%realHwnd%_monitor := 2
    saved := [{m: 1, v: 3, ids: realHwnd . ";"}]

    Monitor_#1_aView_#1 := 1
    Manager__restoreViewLists(saved, realHwnd . ";")
    hiddenAfter := Not DllCall("IsWindowVisible", "Ptr", realHwnd)

    Window_#%realHwnd%_monitor := 2
    Monitor_#1_aView_#1 := 3
    Manager__restoreViewLists(saved, realHwnd . ";")
    shownAfter := DllCall("IsWindowVisible", "Ptr", realHwnd)

    Gui, LDAdopt:Destroy
    Manager_managedWndIds := before
    View_#1_#3_wndIds := ""
    Monitor_#1_aView_#1 := ""
    Yunit.Assert(hiddenAfter, "adopted into inactive view but still visible")
    Yunit.Assert(shownAfter, "adopted into active view but not shown")
    Yunit.Assert(Not Manager_hideShow, "Manager_hideShow left set")
  }
}
