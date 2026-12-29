<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

/** Prosba "powiadom mnie, gdy czesc bedzie dostepna". */
#[ORM\Entity]
#[ORM\Table(name: 'app_stock_alert')]
#[ORM\Index(name: 'app_stock_alert_pending', columns: ['notified_at'])]
class StockAlert
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\Column(length: 180)]
    private string $email;

    #[ORM\Column(name: 'locale_code', length: 10)]
    private string $localeCode;

    #[ORM\Column(name: 'created_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $createdAt;

    #[ORM\Column(name: 'notified_at', type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $notifiedAt = null;

    public function __construct(Product $product, string $email, string $localeCode)
    {
        $this->product = $product;
        $this->email = mb_strtolower(trim($email));
        $this->localeCode = $localeCode;
        $this->createdAt = new \DateTimeImmutable();
    }

    public function getId(): ?int { return $this->id; }
    public function getProduct(): Product { return $this->product; }
    public function getEmail(): string { return $this->email; }
    public function getLocaleCode(): string { return $this->localeCode; }
    public function getCreatedAt(): \DateTimeImmutable { return $this->createdAt; }
    public function getNotifiedAt(): ?\DateTimeImmutable { return $this->notifiedAt; }
    public function markNotified(): void { $this->notifiedAt = new \DateTimeImmutable(); }
}
