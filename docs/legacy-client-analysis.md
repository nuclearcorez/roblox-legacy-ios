# Legacy iOS Roblox client: static analysis notes

## Scope

This document records strings and metadata observed in the historical iOS 6 IPA inspected by the `inspect-ipa` workflow. It is static analysis only: strings prove that code paths or identifiers were compiled into the executable, not that the corresponding endpoints still work today.

The app executable is a **Mach-O ARMv7** binary. This matches the 32-bit CPU architecture used by the iPhone 5. The IPA is an old client build; this does not make it compatible with current Roblox services or guarantee installation/signing on a particular iOS build.

## Native engine components found

The executable contains native symbols / type names for:

- `RBX::SecurePlayerGame`
- `RBX::LoginService`
- `RBX::CookiesService`
- `RBX::AsyncHttpQueue`
- `PlaceLauncher`
- `JoinGameRequest`

These are native client components, not just UI labels. Their presence is evidence that the IPA includes substantial game-client code. Static strings alone do not establish that every component can still complete its work against current services.

## Login and session clues

Observed identifiers include:

- `mobileapi/login`
- `LoginService`
- `CookiesService`
- `authenticationTicket`
- `ClientTicket`
- `TicketProcessed`

This indicates a legacy login/session flow involving Roblox cookies and an authentication ticket. The exact request body, credential handling, ticket issuance rules, and current server compatibility have **not** been established from these strings alone. Do not implement a clone that asks users to paste passwords, session cookies, or private tickets into a third-party service.

## Place-launch / join flow

Observed URL templates and identifiers include:

```text
%sGame/PlaceLauncher.ashx?request=%s&%s=%d&isPartyLeader=false&gender=&isTeleport=false
%sGame/PlaceLauncher.ashx?request=CheckGameJobStatus&jobId=%s
Game/PlaceLauncher.ashx?request=RequestGame&placeId=%d&isPartyLeader=false&gender=&isTeleport=false
%s/Game/PlaceLauncher.ashx?request=RequestGameJob&placeId=%d&gameId=%s&isPartyLeader=false&gender=&isTeleport=true
%s/Game/PlaceLauncher.ashx?request=RequestGame&placeId=%d&isPartyLeader=false&gender=&isTeleport=true
%sGame/Join.ashx?userID=%i&serverPort=%i&server=%s
```

Additional strings:

- `RequestGame`
- `RequestGameJob`
- `CheckGameJobStatus`
- `join.ashx`
- `joinScriptUrl`
- `joinScript`
- `GetPlaceLauncher.ashx`
- `startGameWithJoinScript:controller:presentGameAutomatically:`
- `runJoinScriptWithUrl:`

### Likely high-level sequence

1. The client requests a place launch using `PlaceLauncher.ashx`, with a `RequestGame` or `RequestGameJob` request.
2. For job-based launches, it can poll `CheckGameJobStatus` using a `jobId`.
3. The client has code to handle a returned join script URL and execute it.
4. A separate legacy `Join.ashx` path includes user ID, server port, and server address parameters.

This is a reconstruction from embedded strings and symbol names, not a verified live request trace. Exact response JSON, headers, redirects, and transport protocol still need investigation.

## Asset and HTTP clues

Observed strings include:

- `/asset/`
- `http://www.roblox.com/Asset?id=%s`
- `http://www.roblox.com/asset/?`
- `RBX::AsyncHttpQueue`

The binary also contains old plain-HTTP URL literals. Their presence does **not** mean those endpoints are currently available or that a new client should disable TLS validation. Any compatibility implementation should use HTTPS with normal certificate validation.

## Recommended engineering order

1. Continue static analysis of the ARMv7 executable: Objective-C class/selector metadata, imported symbols, URL construction call sites, and the code around `PlaceLauncher`.
2. Build a protocol specification from evidence, clearly separating confirmed request templates from unknown response formats.
3. Test only public, non-authenticated endpoints first. Record status codes and current behavior without collecting account credentials or session cookies.
4. Keep the existing native engine separate from any compatibility service. A thin compatibility layer cannot replace missing engine functionality or the real-time game transport.
5. Do not redistribute the proprietary Roblox executable, assets, or extracted copyrighted resources in this repository or its Cydia package.

## Current status

- [x] Retrieved the historical IPA from the project's GitHub Actions artifact.
- [x] Confirmed the executable is ARMv7.
- [x] Found native engine, login, cookie, HTTP queue, and place-launch identifiers.
- [x] Found legacy place-launch and join URL templates.
- [ ] Disassembled the relevant launch/login routines to establish exact request/response behavior.
- [ ] Verified any legacy endpoint is still operational.
- [ ] Built or tested a functioning iOS 6.1.4 client.

**Bottom line:** the old IPA provides a real ARMv7 client engine and a concrete legacy join-flow lead. It is not yet a working modern Roblox client; backend and realtime protocol compatibility remain unproven.
