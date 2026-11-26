# Default value registration

How default values end up in the registration domain, and when to opt out.

## Overview

`UserDefaults` has a registration domain: values associated to keys, like in the user's defaults database, but transient and never written to disk. Usually you register them all at once when the app starts.

DefaultsWrapper does it for you. When a wrapper is created with a default value, that value is added to the registration domain. Declaring, registering and wrapping a value takes one line.

Values you don't wrap still need to be registered by hand.

## Opting out

If the same key is wrapped in several places with different default values, the registered one depends on execution order. To avoid surprises, pass `false` to `registerValue`:

```swift
@Defaults("NumberOfPlayers", registerValue: false)
var playerCount: Int = 3
```

Every wrapper, ``DefaultsValue`` and ``DefaultObservable`` accept this parameter.

## Optionals

A `nil` default value is never registered. See <doc:Dealing-with-optionals>.
