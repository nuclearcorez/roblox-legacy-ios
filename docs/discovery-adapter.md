# Experience discovery and metadata adapter

## What is implemented

`RLExperience` is a small legacy-compatible model for public experience metadata. It maps the `id`, `rootPlaceId`, `name`, `description`, `playing`, `maxPlayers`, and `visits` fields from Roblox's games metadata response.

`RLDiscoveryAdapter` currently does two deliberately narrow jobs:

1. Builds an HTTPS URL for `GET https://games.roblox.com/v1/games?universeIds=...` when the caller already has one or more positive universe IDs.
2. Parses the response's top-level `data` array into `RLExperience` objects, skipping malformed rows and reporting malformed top-level responses.

Roblox's current Creator Hub reference lists `GET /v1/games` as an experimental endpoint with no cookie requirement. It retrieves details for known games; it is **not** a global Discover/search endpoint. See [Roblox games API reference](https://create.roblox.com/docs/cloud/reference/domains/games).

## What is not implemented

- A verified global Discover feed.
- Search ranking, categories, recommendations, or pagination.
- Thumbnails and icons.
- Authentication, favorites, joining, or game-server transport.
- UI wiring or a tested live request on iOS 6.1.4.

Roblox announced newer Explore and omni-search routes for its Discover experience in a Developer Forum post. Those routes are not equivalent to the documented metadata lookup and may change. They are intentionally not hard-coded as a production dependency until their current request parameters, response schema, and compatibility requirements are verified.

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
