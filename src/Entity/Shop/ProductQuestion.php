<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

/** Pytanie klienta o produkt ("czy pasuje do...?") z odpowiedzia sklepu. Publiczne po odpowiedzi. */
#[ORM\Entity]
#[ORM\Table(name: 'app_product_question')]
#[ORM\Index(name: 'app_product_question_public', columns: ['product_id', 'published'])]
class ProductQuestion
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\Column(name: 'author_name', length: 80)]
    private string $authorName;

    #[ORM\Column(length: 180)]
    private string $email;

    #[ORM\Column(type: 'text')]
    private string $question;

    #[ORM\Column(type: 'text', nullable: true)]
    private ?string $answer = null;

    #[ORM\Column(options: ['default' => false])]
    private bool $published = false;

    #[ORM\Column(name: 'created_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $createdAt;

    #[ORM\Column(name: 'answered_at', type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $answeredAt = null;

    public function __construct(Product $product, string $authorName, string $email, string $question)
    {
        $this->product = $product;
        $this->authorName = $authorName;
        $this->email = $email;
        $this->question = $question;
        $this->createdAt = new \DateTimeImmutable();
    }

    public function getId(): ?int { return $this->id; }
    public function getProduct(): Product { return $this->product; }
    public function getAuthorName(): string { return $this->authorName; }
    public function getEmail(): string { return $this->email; }
    public function getQuestion(): string { return $this->question; }
    public function getAnswer(): ?string { return $this->answer; }
    public function setAnswer(?string $answer, bool $publish): void
    {
        $answer = null !== $answer ? trim($answer) : '';
        $this->answer = '' === $answer ? null : $answer;
        $this->answeredAt = null !== $this->answer ? ($this->answeredAt ?? new \DateTimeImmutable()) : null;
        $this->published = $publish && null !== $this->answer;
    }
    public function isPublished(): bool { return $this->published; }
    public function getCreatedAt(): \DateTimeImmutable { return $this->createdAt; }
    public function getAnsweredAt(): ?\DateTimeImmutable { return $this->answeredAt; }
}
