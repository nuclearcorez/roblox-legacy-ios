# Experience discovery and metadata adapter

## What is implemented

The app now has a keyword-search path using Roblox's unauthenticated omni-search endpoint:

`GET https://apis.roblox.com/search-api/omni-search?searchQuery=...&sessionId=...&pageType=all`

The adapter recursively extracts candidate universe IDs from nested search results, then asks the public games metadata endpoint for canonical titles, player counts, visits, and root place IDs. The Games search bar submits on the keyboard's Search action. Search result schema is not a stable documented contract, so this parser is defensive and must be validated against live responses on the target device.

`RLExperience` is a small legacy-compatible model for public experience metadata. It maps the `id`, `rootPlaceId`, `name`, `description`, `playing`, `maxPlayers`, and `visits` fields from Roblox's games metadata response.

`RLDiscoveryAdapter` currently does two deliberately narrow jobs:

1. Builds an HTTPS URL for `GET https://games.roblox.com/v1/games?universeIds=...` when the caller already has one or more positive universe IDs.
2. Parses the response's top-level `data` array into `RLExperience` objects, skipping malformed rows and reporting malformed top-level responses.

Roblox's current Creator Hub reference lists `GET /v1/games` as an experimental endpoint with no cookie requirement. It retrieves details for known games; it is **not** a global Discover/search endpoint. See [Roblox games API reference](https://create.roblox.com/docs/cloud/reference/domains/games).

## What is not implemented

- A full home-page Explore/Discover feed with curated sorts and pagination.
- Search ranking, categories, recommendations, or pagination.
- Thumbnails and icons.
- Authentication, favorites, joining, or game-server transport.
- UI wiring or a tested live request on iOS 6.1.4.

Roblox announced the Explore and omni-search routes for its Discover experience in a Developer Forum post. The omni-search route is now wired for keyword search; the Explore sorts route is still not implemented. These are not stable documented contracts and may change. See https://devforum.roblox.com/t/official-list-of-deprecated-web-endpoints/62889/59.

## iOS 6 compatibility notes

The model and parser use Foundation APIs available before iOS 6 and manual reference counting. The URL builder accepts numeric universe IDs only. Requests must continue to use HTTPS with normal certificate validation. Do not add a Roblox password, `.ROBLOSECURITY` cookie, API key, or join ticket to this public client.

## Example

```objc
NSURL *url = [RLDiscoveryAdapter metadataURLForUniverseIDs:
    [NSArray arrayWithObjects:[NSNumber numberWithLongLong:123456], nil]];

// Pass url to RLRobloxAPI only after retaining the request object for its full
// asynchronous lifetime. The current networking helper still needs lifecycle
// and response-size hardening before it is used by the UI.
```

This adapter is a parser/URL-construction milestone, not a claim that the legacy app can currently browse or launch Roblox experiences.
