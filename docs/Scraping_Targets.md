### Websites that track the information we need
#### StubHub
-> https://www.stubhub.com/secure/Search?q=west+lafayette&searchGuid=EEDB7E47-22B1-4F7D-A1A7-3CE7804EAF2B
after ?q= in that link, any prompt with + for spaces will return search results

-> https://www.stubhub.com/purdue-boilermakers-basketball-west-lafayette-tickets-11-4-2025/event/158184611/?qid=4ba200b1-4aa9-4c7b-bf6c-c111cc639a87&iid=7e19e67b-6129-4927-a1af-26b2d473ee4e&index=stubhub&ut=62b4ee85a7319b7673eb3ed6c4982c463b8201ad&quantity=2

this link is a hard link to an event page (in this case the purdue basketball game on 11/4/25). quantity=x changes the number of tickets being searched for. This link shows prices including fees by default

#### StudentSeats
-> https://studentseats.com/[school name] 
takes you to a page with a list of events for that school

-> https://studentseats.com/Game?forumId=2260

-> The last number is an event id, each game has a unique one. Not sure if there's a great way to figure out what event IDs are active, I'm working on it. This page has prices, sections (for Purdue its all GA student section tickets, not sure if some schools have assigned student section seats), countdown to gameday, min/avg/max price of currently listed and previously sold tickets, event type, teams

**This is a great website to start with. The event pages have a lot of information and it seems to be freely available/not obfuscated at all in the html**
**Also, event pages contain a plain text countdown which could be very useful in like every user story**

#### TicketMaster
-> https://www.ticketmaster.com/purdue-university-mens-basketball-tickets/artist/848064
the number is the relevant part, it takes you to the ticketing page for that event/artist

-> https://www.ticketmaster.com/event/Z7r9jZ1A7Q__9
the last part is the event ID, this is for an event ID page

Ticketmaster is probably tough to scrape as they are a massive ticketing website. If we want to support concert tickets, we'll need to support ticket master. They are less forthcoming with information than other sites, and I don't see a way to track things like number of tickets available or average prices. This is a site worth supporting, but maybe not until after we have data from more useful, more defensive sites

### Other sites
-> gametime.co
could be weird to scrape, they charge more when event is far away and less as the event approaches. Also offer promotions where you get seats not knowing exactly where they will be for a discount. They also don't seem to allow scraping by price, and instead sort by price low to high

-> gotickets.com
I've never used this site and don't know how reliable it is, but it's map view is scrapable, which doesn't seem to be the case for other sites I've found

-> tickpick.com
Another site with concert tickets, I can't figure out how to find specific prices but they show number of available tickets in their filters pages and price ranges everywhere
