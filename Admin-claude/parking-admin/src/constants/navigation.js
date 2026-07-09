import SpaceDashboardRoundedIcon from '@mui/icons-material/SpaceDashboardRounded';
import LocalParkingRoundedIcon from '@mui/icons-material/LocalParkingRounded';
// import HistoryRoundedIcon from '@mui/icons-material/HistoryRoundedIcon';


import BadgeRoundedIcon from '@mui/icons-material/BadgeRounded';
import HistoryRoundedIcon from '@mui/icons-material/HistoryRounded';
import PaymentRoundedIcon from '@mui/icons-material/PaymentRounded';
import { ROUTES } from './routes';

/**
 * Single source of truth for the sidebar menu. Also used to derive the
 * topbar title and breadcrumb trail for the current route, so adding a
 * new page only means adding one entry here instead of updating three
 * places. Entries without an `icon`/route yet are intentionally left out
 * until their page exists (see ROUTES for the full planned path list).
 */
export const NAV_ITEMS = [
  { label: 'Dashboard', icon: SpaceDashboardRoundedIcon, path: ROUTES.DASHBOARD },
  { label: 'Parking Lots', icon: LocalParkingRoundedIcon, path: ROUTES.PARKING_LOTS },

  { label: 'Sessions', icon: HistoryRoundedIcon, path: ROUTES.SESSIONS },
  { label: 'Attendants', icon: BadgeRoundedIcon, path: ROUTES.ATTENDANTS },
  { label: 'Payments', icon: PaymentRoundedIcon, path: ROUTES.PAYMENTS },

];

export function getNavItemByPath(path) {
  return NAV_ITEMS.find((item) => item.path === path);
}
