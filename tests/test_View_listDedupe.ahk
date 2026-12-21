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
}
