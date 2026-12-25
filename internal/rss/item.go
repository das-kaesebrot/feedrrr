package rss

import (
	"time"

	"github.com/mmcdole/gofeed/v2"
)

type RSSItem struct {
	Title       string
	PubDate     time.Time
	Content     string
	Description string
	GUID        string
	Link        string
}

func RSSItemFromGoFeedItem(item gofeed.Item) *RSSItem {
	return &RSSItem{
		Title:       item.Title,
		PubDate:     item.Published,
		Content:     item.Content,
		Description: item.Description,
		GUID:        item.ID,
		Link:        item.Link,
	}
}
