# Hearth TV's use of Home Assistant's core APIs

Owner of the APIs: Home Assistant. This page lists what Hearth TV uses of them directly, outside Hearth's device
API (Hearth's gap 18). It all goes through the long-lived token a person makes for the dashboard panel
([home-assistant.md](../home-assistant.md#dashboard-panel)). Plain HTTP is used only for addresses on the home
network.

| Call | Used for | Code |
| --- | --- | --- |
| REST `POST /api/services/<domain>/<service>` | remote-button actions, pop-up buttons, asking a parent's phone (notify) | `HaApi.callService` |
| REST `GET /api/services`, `GET /api/states`, `GET /api/states/<entity>` | choosing what a button does | `HaApi.services`, `serviceFor`, `actionableEntities` |
| REST `GET /api/camera_proxy/<entity>` | a camera's picture in a pop-up | `HaApi.cameraImage` |
| WebSocket `subscribe_events` for `mobile_app_notification_action` | a parent's answer from their phone | `HaEventSession`, `PhoneApproval` |
| WebSocket `auth/long_lived_access_token` | a token for another TV of the household (named, revocable in the person's profile) | `HaEvents.mintToken` |
| WebSocket `lovelace/dashboards/list`, `lovelace/config` | the dashboard panel | `lib/providers/ha_dashboards.dart` |

Hearth TV changes no Home Assistant configuration through these.
